import 'dart:async';

import '../config/env_config.dart';
import '../network/websocket/notification_web_socket_service.dart';
import '../network/websocket/ws_connection_status.dart';
import 'notification_device_store.dart';
import 'notification_router.dart';
import 'push_notification_service.dart';

/// Centralises FCM registration, token refresh, unregister, and
/// WebSocket lifecycle tied to auth state.
class NotificationLifecycleCoordinator {
  final PushNotificationService _pushService;
  final Future<int?> Function({
    required String token,
    required String platform,
    required String environment,
    required String appVersion,
    required String locale,
    required String timezone,
  })
  _registerDevice;
  final Future<void> Function(String token) _unregisterDevice;
  final NotificationWebSocketService _wsService;
  final NotificationRouter _notificationRouter;
  final EnvConfig _envConfig;
  final NotificationDeviceStore _deviceStore;

  NotificationLifecycleCoordinator(
    PushNotificationService pushService,
    Future<int?> Function({
      required String token,
      required String platform,
      required String environment,
      required String appVersion,
      required String locale,
      required String timezone,
    })
    registerDevice,
    Future<void> Function(String token) unregisterDevice,
    this._wsService,
    this._notificationRouter,
    this._envConfig,
    this._deviceStore,
  ) : _pushService = pushService,
      _registerDevice = registerDevice,
      _unregisterDevice = unregisterDevice;

  int _session = 0;
  StreamSubscription<String>? _tokenRefreshSub;

  Future<int?> registerCurrentDevice() async {
    final session = _session;
    await _pushService.requestPermission();
    if (session != _session) return null;
    final token = await _pushService.getToken();
    if (session != _session) return null;
    if (token != null) {
      return _registerToken(token);
    }
    return null;
  }

  Future<void> unregisterCurrentDevice() async {
    final token = await _pushService.getToken();
    if (token != null) {
      await _unregisterDevice(token);
    }
    await _deviceStore.clearDeviceId();
  }

  void startTokenRefreshListener() {
    _tokenRefreshSub ??= _pushService.onTokenRefresh.listen((newToken) async {
      await _registerToken(newToken, reconnectWebSocketOnDeviceChange: true);
    });
  }

  void stopTokenRefreshListener() {
    _session++;
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }

  Future<void> disconnectAndClearIntent() async {
    stopTokenRefreshListener();
    _wsService.disconnect();
    _notificationRouter.clearPendingIntent();
    await _deviceStore.clearDeviceId();
  }

  Future<int?> _registerToken(
    String token, {
    bool reconnectWebSocketOnDeviceChange = false,
  }) async {
    final session = _session;
    final previousDeviceId = await _deviceStore.readDeviceId();
    if (session != _session) return null;
    final result = await _registerDevice(
      token: token,
      platform: 'android',
      environment: _backendEnvironment(),
      appVersion: _envConfig.appVersion,
      locale: 'ar',
      timezone: _envConfig.timezoneName,
    );

    if (session != _session) return null;
    if (result != null) {
      await _deviceStore.saveDeviceId(result);
      if (session != _session) return null;
      if (reconnectWebSocketOnDeviceChange &&
          previousDeviceId != null &&
          previousDeviceId != result &&
          _isWebSocketActive()) {
        _wsService.manualReconnect();
      }
      return result;
    }
    return null;
  }

  bool _isWebSocketActive() {
    return _wsService.currentStatus == WsConnectionStatus.connected ||
        _wsService.currentStatus == WsConnectionStatus.connecting;
  }

  String _backendEnvironment() {
    final envName = _envConfig.environmentName.trim().toLowerCase();
    return switch (envName) {
      'prod' || 'production' => 'prod',
      'staging' => 'staging',
      _ => 'dev',
    };
  }
}
