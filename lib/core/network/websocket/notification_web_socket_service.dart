import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'socket_connector.dart';

import '../../auth/token_manager.dart';
import '../../config/env_config.dart';
import '../../notifications/notification_device_store.dart';
import 'ws_connection_status.dart';
import 'ws_notification_event.dart';

class NotificationWebSocketService {
  final EnvConfig _envConfig;
  final TokenManager _tokenManager;
  final NotificationDeviceStore _deviceStore;

  NotificationWebSocketService(
    this._envConfig,
    this._tokenManager,
    this._deviceStore,
  );

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _socketSubscription;
  Timer? _reconnectTimer;
  Timer? _degradedRetryTimer;
  Timer? _healthCheckTimer;
  int _reconnectAttempt = 0;
  int _generation = 0;
  bool _disposed = false;
  bool _reconnectScheduled = false;
  WsConnectionStatus _connectionStatus = WsConnectionStatus.disconnected;
  final _pendingQueue = <Map<String, dynamic>>[];

  final _eventController = StreamController<WsNotificationEvent>.broadcast();
  final _statusController = StreamController<WsConnectionStatus>.broadcast();

  Stream<WsNotificationEvent> get events => _eventController.stream;
  Stream<WsConnectionStatus> get connectionStatus => _statusController.stream;

  WsConnectionStatus get currentStatus => _connectionStatus;

  Future<void> connect() async {
    if (_disposed) return;
    if (_connectionStatus == WsConnectionStatus.connecting ||
        _connectionStatus == WsConnectionStatus.connected) {
      return;
    }
    _cancelTimers();
    _drainDegradedRetry();
    final attempt = ++_generation;
    _setStatus(WsConnectionStatus.connecting);

    try {
      final token = await _tokenManager.readAccessToken();
      if (attempt != _generation) return;
      if (token == null || token.isEmpty) {
        _setStatus(WsConnectionStatus.disconnected);
        return;
      }

      final baseUrl = _resolveBaseUrl();
      final deviceId = await _deviceStore.readDeviceId();
      if (attempt != _generation) return;
      // Tokens in query params are a backend-side contract.
      // If the backend adds header/subprotocol support, move token out of the URI.
      final uri = Uri.parse('$baseUrl/ws/notifications/').replace(
        queryParameters: {
          'token': token,
          if (deviceId != null) 'device_id': deviceId.toString(),
        },
      );

      final channel = connectErpSocket(uri);
      _channel = channel;

      _socketSubscription = channel.stream.listen(
        (data) {
          if (attempt == _generation) _onData(data);
        },
        onError: (Object error) {
          if (attempt == _generation) _onDone();
        },
        onDone: () {
          if (attempt == _generation) _onDone();
        },
        cancelOnError: false,
      );

      await channel.ready.timeout(const Duration(seconds: 10));
      if (_disposed || _channel != channel) {
        return;
      }

      _reconnectAttempt = 0;
      _setStatus(WsConnectionStatus.connected);
      _drainQueue();
      _startHealthCheck();
    } catch (error) {
      if (attempt != _generation) return;
      debugPrint('WS connect error: ${error.runtimeType}');
      _closeSocket();
      _scheduleReconnect();
    }
  }

  void disconnect() {
    _reconnectAttempt = 0;
    _cancelTimers();
    _drainDegradedRetry();
    _closeSocket();
    _pendingQueue.clear();
    _setStatus(WsConnectionStatus.disconnected);
  }

  void manualReconnect() {
    disconnect();
    connect();
  }

  void markRead(int notificationId) {
    _sendAction({'action': 'mark_read', 'notification_id': notificationId});
  }

  void markAllRead() {
    _sendAction({'action': 'mark_all_read'});
  }

  void getUnreadCount() {
    _sendAction({'action': 'get_unread_count'});
  }

  void getNotifications({int limit = 20, int offset = 0}) {
    _sendAction({
      'action': 'get_notifications',
      'limit': limit,
      'offset': offset,
    });
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _cancelTimers();
    _drainDegradedRetry();
    _closeSocket();
    _pendingQueue.clear();
    _eventController.close();
    _statusController.close();
  }

  void _onData(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      _parseMessage(json);
    } catch (error) {
      debugPrint('WS _onData parse error: $error raw=$raw');
    }
  }

  void _parseMessage(Map<String, dynamic> json) {
    final type = json['type'] as String?;

    switch (type) {
      case 'initial':
        final unreadCount = json['unread_count'] as int? ?? 0;
        final notifications = _parseRawNotifications(json['notifications']);
        _eventController.add(
          InitialNotifications(
            unreadCount: unreadCount,
            notifications: notifications,
          ),
        );

      case 'new_notification':
        final notificationData = json['notification'] as Map<String, dynamic>?;
        if (notificationData != null) {
          _eventController.add(
            NewNotificationEvent(notification: notificationData),
          );
        }

      case 'read_confirmed':
        final notificationId = json['id'] as int? ?? 0;
        final success = json['success'] as bool? ?? false;
        final notificationData = json['notification'] as Map<String, dynamic>?;
        _eventController.add(
          ReadConfirmed(
            notificationId: notificationId,
            success: success,
            notification: notificationData,
          ),
        );

      case 'all_read_confirmed':
        final count = json['count'] as int? ?? 0;
        final unreadCount = json['unread_count'] as int? ?? 0;
        _eventController.add(
          AllReadConfirmed(count: count, unreadCount: unreadCount),
        );

      case 'unread_count':
        final count = json['count'] as int? ?? 0;
        _eventController.add(UnreadCountEvent(count: count));

      case 'notifications_list':
        final notifications = _parseRawNotifications(json['notifications']);
        final count = json['count'] as int? ?? 0;
        _eventController.add(
          NotificationsListEvent(notifications: notifications, count: count),
        );
    }
  }

  List<Map<String, dynamic>> _parseRawNotifications(dynamic data) {
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().toList();
  }

  void _onDone() {
    _closeSocket();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed) return;

    _setStatus(WsConnectionStatus.disconnected);
    if (_reconnectScheduled) {
      return;
    }
    _reconnectAttempt++;

    if (_reconnectAttempt > 5) {
      _setStatus(WsConnectionStatus.degraded);
      _startDegradedRetry();
      return;
    }

    final baseDelay = min(pow(2, _reconnectAttempt).toInt() * 1000, 30000);
    final jitter = Random().nextDouble() * 0.5 * baseDelay;
    final delay = baseDelay + jitter;

    _reconnectScheduled = true;
    _reconnectTimer = Timer(Duration(milliseconds: delay.ceil()), () {
      _reconnectScheduled = false;
      if (!_disposed) connect();
    });
  }

  void _startDegradedRetry() {
    _drainDegradedRetry();
    _degradedRetryTimer = Timer(const Duration(seconds: 60), () {
      if (_disposed) return;
      _reconnectAttempt = 0;
      connect();
    });
  }

  void _drainDegradedRetry() {
    _degradedRetryTimer?.cancel();
    _degradedRetryTimer = null;
  }

  // REST persists read changes. Keep only bounded, best-effort socket updates.
  void _enqueue(Map<String, dynamic> action) {
    final kind = action['action'];
    if (kind == 'ping') return;
    if (kind == 'mark_all_read') {
      _pendingQueue.removeWhere((item) => item['action'] == 'mark_read');
    }
    _pendingQueue.removeWhere((item) => mapEquals(item, action));
    if (_pendingQueue.length >= 100) {
      final query = _pendingQueue.indexWhere(
        (item) =>
            item['action'] == 'get_notifications' ||
            item['action'] == 'get_unread_count',
      );
      if (query < 0 && kind != 'mark_read' && kind != 'mark_all_read') return;
      _pendingQueue.removeAt(
        query >= 0
            ? query
            : _pendingQueue.indexWhere((item) => item['action'] == 'mark_read'),
      );
    }
    _pendingQueue.add(action);
  }

  void _sendAction(Map<String, dynamic> action) {
    if (_disposed) return;
    if (_channel != null && _connectionStatus == WsConnectionStatus.connected) {
      try {
        _channel!.sink.add(jsonEncode(action));
      } catch (error) {
        debugPrint('WS sendAction error: $error action=$action');
        _enqueue(action);
      }
    } else {
      _enqueue(action);
    }
  }

  void _drainQueue() {
    var failedCount = 0;
    final toDrain = List<Map<String, dynamic>>.from(_pendingQueue);
    _pendingQueue.clear();
    for (final action in toDrain) {
      try {
        _channel!.sink.add(jsonEncode(action));
      } catch (error) {
        failedCount++;
        debugPrint('WS drainQueue error: $error action=$action');
        _enqueue(action);
      }
    }
    if (failedCount > 0) {
      debugPrint(
        'WS drainQueue: $failedCount/${toDrain.length} actions re-queued',
      );
    }
  }

  void _startHealthCheck() {
    _drainHealthCheck();
    _healthCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_connectionStatus == WsConnectionStatus.connected) {
        _sendAction({'action': 'ping'});
      }
    });
  }

  void _drainHealthCheck() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = null;
  }

  void _cancelTimers() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectScheduled = false;
  }

  void _setStatus(WsConnectionStatus status) {
    _connectionStatus = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }

  String _resolveBaseUrl() {
    final envName = _envConfig.environmentName.trim().toLowerCase();
    final isProduction = envName == 'prod' || envName == 'production';
    var baseUrl = _envConfig.wsBaseUrl.trim();

    if (baseUrl.isEmpty) {
      baseUrl = _envConfig.apiBaseUrl
          .trim()
          .replaceFirst('https://', 'wss://')
          .replaceFirst('http://', 'ws://');
    }

    if (!baseUrl.startsWith('ws://') && !baseUrl.startsWith('wss://')) {
      baseUrl = '${isProduction ? 'wss' : 'ws'}://$baseUrl';
    }

    if (isProduction && baseUrl.startsWith('ws://')) {
      baseUrl = baseUrl.replaceFirst('ws://', 'wss://');
    }

    return baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
  }

  void _closeSocket() {
    _generation++;
    _drainHealthCheck();
    _socketSubscription?.cancel();
    _socketSubscription = null;
    _channel?.sink.close();
    _channel = null;
  }
}

@visibleForTesting
extension NotificationQueueDiagnostics on NotificationWebSocketService {
  int get pendingCount => _pendingQueue.length;
}
