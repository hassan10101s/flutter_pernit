import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/config/env_config.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/network/websocket/notification_web_socket_service.dart';
import 'package:flutter_pernit/core/network/websocket/ws_connection_status.dart';
import 'package:flutter_pernit/core/network/websocket/ws_notification_event.dart';
import 'package:flutter_pernit/core/notifications/notification_device_store.dart';
import 'package:flutter_pernit/core/notifications/notification_lifecycle_coordinator.dart';
import 'package:flutter_pernit/core/notifications/notification_router.dart';
import 'package:flutter_pernit/core/notifications/push_notification_service.dart';
import 'package:flutter_pernit/features/notifications/domain/entities/notification_page.dart';
import 'package:flutter_pernit/features/notifications/domain/repos/notifications_repository.dart';
import 'package:flutter_pernit/features/notifications/domain/usecases/register_push_device_use_case.dart';
import 'package:flutter_pernit/features/notifications/domain/usecases/unregister_push_device_use_case.dart';

void main() {
  group('NotificationLifecycleCoordinator', () {
    test(
      'registerCurrentDevice saves backend notification device id',
      () async {
        final pushService = _FakePushNotificationService(token: 'fcm-token');
        final registerUseCase = _FakeRegisterPushDeviceUseCase(deviceId: 12);
        final deviceStore = _FakeNotificationDeviceStore();

        final coordinator = NotificationLifecycleCoordinator(
          pushService,
          registerUseCase,
          _FakeUnregisterPushDeviceUseCase(),
          _FakeWsService(),
          NotificationRouter(),
          EnvConfig.instance,
          deviceStore,
        );

        final deviceId = await coordinator.registerCurrentDevice();

        expect(deviceId, 12);
        expect(await deviceStore.readDeviceId(), 12);
        expect(registerUseCase.token, 'fcm-token');
        expect(registerUseCase.platform, 'android');
        expect(registerUseCase.environment, 'dev');
        expect(registerUseCase.appVersion, '1.0.0+1');
        expect(registerUseCase.locale, 'ar');
        expect(registerUseCase.timezone, 'Africa/Cairo');
      },
    );

    test(
      'unregisterCurrentDevice clears stored notification device id',
      () async {
        final deviceStore = _FakeNotificationDeviceStore()..deviceId = 12;
        final unregisterUseCase = _FakeUnregisterPushDeviceUseCase();

        final coordinator = NotificationLifecycleCoordinator(
          _FakePushNotificationService(token: 'fcm-token'),
          _FakeRegisterPushDeviceUseCase(deviceId: 12),
          unregisterUseCase,
          _FakeWsService(),
          NotificationRouter(),
          EnvConfig.instance,
          deviceStore,
        );

        await coordinator.unregisterCurrentDevice();

        expect(unregisterUseCase.token, 'fcm-token');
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

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
}

class _FakeRegisterPushDeviceUseCase extends RegisterPushDeviceUseCase {
  final int deviceId;
  String? token;
  String? platform;
  String? environment;
  String? appVersion;
  String? locale;
  String? timezone;

  _FakeRegisterPushDeviceUseCase({required this.deviceId})
    : super(_FakeNotificationsRepository());

  @override
  Future<ApiResult<int>> call({
    required String token,
    required String platform,
    required String environment,
    required String appVersion,
    required String locale,
    required String timezone,
  }) async {
    this.token = token;
    this.platform = platform;
    this.environment = environment;
    this.appVersion = appVersion;
    this.locale = locale;
    this.timezone = timezone;
    return ApiSuccess(deviceId);
  }
}

class _FakeUnregisterPushDeviceUseCase extends UnregisterPushDeviceUseCase {
  String? token;

  _FakeUnregisterPushDeviceUseCase() : super(_FakeNotificationsRepository());

  @override
  Future<ApiResult<void>> call(String token) async {
    this.token = token;
    return const ApiSuccess(null);
  }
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

class _FakeNotificationsRepository implements NotificationsRepository {
  @override
  Future<ApiResult<NotificationPage>> getNotifications({
    int page = 1,
    int pageSize = 20,
  }) async {
    return const ApiSuccess(
      NotificationPage(items: [], totalCount: 0, hasMore: false),
    );
  }

  @override
  Future<ApiResult<int>> getUnreadCount() async => const ApiSuccess(0);

  @override
  Future<ApiResult<void>> markAllRead() async => const ApiSuccess(null);

  @override
  Future<ApiResult<void>> markRead(int notificationId) async {
    return const ApiSuccess(null);
  }

  @override
  Future<ApiResult<int>> registerPushDevice({
    required String token,
    required String platform,
    required String environment,
    required String appVersion,
    required String locale,
    required String timezone,
  }) async {
    return const ApiSuccess(12);
  }

  @override
  Future<ApiResult<void>> unregisterPushDevice(String token) async {
    return const ApiSuccess(null);
  }
}
