import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/config/env_config.dart';
import 'package:flutter_pernit/core/network/websocket/notification_web_socket_service.dart';
import 'package:flutter_pernit/core/network/websocket/ws_connection_status.dart';
import 'package:flutter_pernit/core/network/websocket/ws_notification_event.dart';
import 'package:flutter_pernit/core/notifications/notification_device_store.dart';
import 'package:flutter_pernit/core/notifications/notification_lifecycle_coordinator.dart';
import 'package:flutter_pernit/core/notifications/notification_router.dart';
import 'package:flutter_pernit/core/notifications/push_notification_service.dart';

void main() {
  group('NotificationLifecycleCoordinator', () {
    test('disconnect removes the token refresh subscription', () async {
      final push = _FakePushNotificationService(token: 'test');
      final coordinator = NotificationLifecycleCoordinator(
        push,
        ({
          required String token,
          required String platform,
          required String environment,
          required String appVersion,
          required String locale,
          required String timezone,
        }) async => 12,
        (_) async {},
        _FakeWsService(),
        NotificationRouter(),
        EnvConfig.instance,
        _FakeNotificationDeviceStore(),
      );
      coordinator.startTokenRefreshListener();
      coordinator.startTokenRefreshListener();
      expect(push.refresh.hasListener, isTrue);
      await coordinator.disconnectAndClearIntent();
      expect(push.refresh.hasListener, isFalse);
      await push.refresh.close();
    });

    test(
      'registerCurrentDevice saves backend notification device id',
      () async {
        String? capturedToken;
        String? capturedPlatform;
        String? capturedEnvironment;
        String? capturedAppVersion;
        String? capturedLocale;
        String? capturedTimezone;
        final pushService = _FakePushNotificationService(token: 'fcm-token');
        final deviceStore = _FakeNotificationDeviceStore();

        final coordinator = NotificationLifecycleCoordinator(
          pushService,
          ({
            required String token,
            required String platform,
            required String environment,
            required String appVersion,
            required String locale,
            required String timezone,
          }) async {
            capturedToken = token;
            capturedPlatform = platform;
            capturedEnvironment = environment;
            capturedAppVersion = appVersion;
            capturedLocale = locale;
            capturedTimezone = timezone;
            return 12;
          },
          (_) async {},
          _FakeWsService(),
          NotificationRouter(),
          EnvConfig.instance,
          deviceStore,
        );

        final deviceId = await coordinator.registerCurrentDevice();

        expect(deviceId, 12);
        expect(await deviceStore.readDeviceId(), 12);
        expect(capturedToken, 'fcm-token');
        expect(capturedPlatform, 'android');
        expect(capturedEnvironment, 'dev');
        expect(capturedAppVersion, '1.0.0+1');
        expect(capturedLocale, 'ar');
        expect(capturedTimezone, 'Africa/Cairo');
      },
    );

    test(
      'unregisterCurrentDevice clears stored notification device id',
      () async {
        final deviceStore = _FakeNotificationDeviceStore()..deviceId = 12;
        String? capturedToken;

        final coordinator = NotificationLifecycleCoordinator(
          _FakePushNotificationService(token: 'fcm-token'),
          ({
            required String token,
            required String platform,
            required String environment,
            required String appVersion,
            required String locale,
            required String timezone,
          }) async => 12,
          (String token) async {
            capturedToken = token;
          },
          _FakeWsService(),
          NotificationRouter(),
          EnvConfig.instance,
          deviceStore,
        );

        await coordinator.unregisterCurrentDevice();

        expect(capturedToken, 'fcm-token');
        expect(await deviceStore.readDeviceId(), isNull);
      },
    );
  });
}

class _FakePushNotificationService extends PushNotificationService {
  final String? token;

  _FakePushNotificationService({required this.token});

  @override
  Future<NotificationSettings> requestPermission() async {
    return const NotificationSettings(
      alert: AppleNotificationSetting.notSupported,
      announcement: AppleNotificationSetting.notSupported,
      authorizationStatus: AuthorizationStatus.authorized,
      badge: AppleNotificationSetting.notSupported,
      carPlay: AppleNotificationSetting.notSupported,
      criticalAlert: AppleNotificationSetting.notSupported,
      lockScreen: AppleNotificationSetting.notSupported,
      notificationCenter: AppleNotificationSetting.notSupported,
      providesAppNotificationSettings: AppleNotificationSetting.notSupported,
      showPreviews: AppleShowPreviewSetting.notSupported,
      sound: AppleNotificationSetting.notSupported,
      timeSensitive: AppleNotificationSetting.notSupported,
    );
  }

  @override
  Future<String?> getToken() async => token;

  final refresh = StreamController<String>.broadcast();
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
}

class _FakeNotificationDeviceStore implements NotificationDeviceStore {
  int? deviceId;

  @override
  Future<void> saveDeviceId(int deviceId) async {
    this.deviceId = deviceId;
  }

  @override
  Future<int?> readDeviceId() async => deviceId;

  @override
  Future<void> clearDeviceId() async {
    deviceId = null;
  }

  final displayedNotificationIds = <int>{};

  @override
  Future<bool> hasDisplayedNotification(int notificationId) async {
    return displayedNotificationIds.contains(notificationId);
  }

  @override
  Future<void> rememberDisplayedNotification(int notificationId) async {
    displayedNotificationIds.add(notificationId);
  }
}

class _FakeWsService implements NotificationWebSocketService {
  @override
  Stream<WsNotificationEvent> get events => const Stream.empty();

  @override
  Stream<WsConnectionStatus> get connectionStatus => const Stream.empty();

  @override
  WsConnectionStatus get currentStatus => WsConnectionStatus.disconnected;

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}

  @override
  void dispose() {}

  @override
  void getNotifications({int limit = 20, int offset = 0}) {}

  @override
  void getUnreadCount() {}

  @override
  void manualReconnect() {}

  @override
  void markAllRead() {}

  @override
  void markRead(int notificationId) {}
}
