import 'dart:async';

import '../../features/notifications/domain/usecases/register_push_device_use_case.dart';
import '../../features/notifications/domain/usecases/unregister_push_device_use_case.dart';
import '../config/env_config.dart';
import '../errors/api_result.dart';
import '../network/websocket/notification_web_socket_service.dart';
import '../network/websocket/ws_connection_status.dart';
import 'notification_device_store.dart';
import 'notification_router.dart';
import 'push_notification_service.dart';

/// Centralises FCM registration, token refresh, unregister, and
/// WebSocket lifecycle tied to auth state.
class NotificationLifecycleCoordinator {
  final PushNotificationService _pushService;
  final RegisterPushDeviceUseCase _registerUseCase;
  final UnregisterPushDeviceUseCase _unregisterUseCase;
  final NotificationWebSocketService _wsService;
  final NotificationRouter _notificationRouter;
  final EnvConfig _envConfig;
  final NotificationDeviceStore _deviceStore;

  NotificationLifecycleCoordinator(
    this._pushService,
    this._registerUseCase,
    this._unregisterUseCase,
    this._wsService,
    this._notificationRouter,
    this._envConfig,
    this._deviceStore,
  );

  StreamSubscription<String>? _tokenRefreshSub;

  Future<int?> registerCurrentDevice() async {
    await _pushService.requestPermission();
    final token = await _pushService.getToken();
    if (token != null) {
      return _registerToken(token);
    }
    return null;
  }

  Future<void> unregisterCurrentDevice() async {
    final token = await _pushService.getToken();
    if (token != null) {
      await _unregisterUseCase.call(token);
    }
    await _deviceStore.clearDeviceId();
  }

  void startTokenRefreshListener() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = _pushService.onTokenRefresh.listen((newToken) async {
      await _registerToken(newToken, reconnectWebSocketOnDeviceChange: true);
    });
  }

  void stopTokenRefreshListener() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }

  Future<void> disconnectAndClearIntent() async {
    _wsService.disconnect();
    _notificationRouter.clearPendingIntent();
    await _deviceStore.clearDeviceId();
  }

  Future<int?> _registerToken(
    String token, {
    bool reconnectWebSocketOnDeviceChange = false,
  }) async {
    final previousDeviceId = await _deviceStore.readDeviceId();
    final result = await _registerUseCase.call(
      token: token,
      platform: 'android',
      environment: _backendEnvironment(),
      appVersion: _envConfig.appVersion,
      locale: 'ar',
      timezone: _envConfig.timezoneName,
    );

    switch (result) {
      case ApiSuccess<int>(data: final deviceId):
        await _deviceStore.saveDeviceId(deviceId);
        if (reconnectWebSocketOnDeviceChange &&
            previousDeviceId != null &&
            previousDeviceId != deviceId &&
            _isWebSocketActive()) {
          _wsService.manualReconnect();
        }
        return deviceId;
      case ApiFailure<int>():
        return null;
    }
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
