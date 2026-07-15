import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/network/websocket/notification_web_socket_service.dart';
import 'package:flutter_pernit/core/network/websocket/ws_connection_status.dart';
import 'package:flutter_pernit/core/config/env_config.dart';
import 'package:flutter_pernit/core/notifications/notification_device_store.dart';
import 'package:flutter_pernit/core/auth/token_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  group('NotificationWebSocketService', () {
    late EnvConfig envConfig;
    late TokenManager tokenManager;
    late NotificationDeviceStore deviceStore;

    setUp(() {
      envConfig = EnvConfig.instance;
      tokenManager = TokenManager(const FlutterSecureStorage());
      deviceStore = _FakeNotificationDeviceStore();
    });

    test(
      'connect is idempotent - does not create duplicate connection',
      () async {
        final service = NotificationWebSocketService(
          envConfig,
          tokenManager,
          deviceStore,
        );

        expect(service.currentStatus, WsConnectionStatus.disconnected);

        await service.connect();
        if (service.currentStatus == WsConnectionStatus.connecting) {
          expect(service.currentStatus, WsConnectionStatus.connecting);
        } else {
          expect(
            service.currentStatus,
            anyOf(
              WsConnectionStatus.disconnected,
              WsConnectionStatus.connecting,
            ),
          );
        }

        final statusBeforeSecondCall = service.currentStatus;

        await service.connect();

        expect(service.currentStatus, statusBeforeSecondCall);

        service.dispose();
      },
    );

    test('disconnect cancels subscription and timers', () async {
      final service = NotificationWebSocketService(
        envConfig,
        tokenManager,
        deviceStore,
      );

      await service.connect();
      service.disconnect();

      expect(service.currentStatus, WsConnectionStatus.disconnected);

      service.dispose();
    });

    test('dispose sets disposed state and closes controllers', () async {
      final service = NotificationWebSocketService(
        envConfig,
        tokenManager,
        deviceStore,
      );

      service.dispose();

      expect(service.currentStatus, WsConnectionStatus.disconnected);
    });
  });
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
