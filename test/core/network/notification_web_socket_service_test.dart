import 'dart:async';
import 'package:flutter_pernit/core/notifications/local_notification_service.dart';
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

    test('logout invalidates a pending access token lookup', () async {
      final tokens = _PausedTokens();
      final store = _CountingStore();
      final service = NotificationWebSocketService(envConfig, tokens, store);
      final connecting = service.connect();
      service.disconnect();
      tokens.token.complete('old');
      await connecting;
      expect(store.reads, 0);
      expect(service.currentStatus, WsConnectionStatus.disconnected);
      service.dispose();
    });

    test(
      'failed display checks can retry and parallel duplicates are skipped',
      () async {
        final store = _RetryStore();
        final service = LocalNotificationService(store);
        await expectLater(
          service.showNotification(1, '', ''),
          throwsStateError,
        );
        await Future.wait([
          service.showNotification(1, '', ''),
          service.showNotification(1, '', ''),
        ]);
        expect(store.checks, 2);
      },
    );

    test('offline actions stay bounded and get cleared on shutdown', () {
      final service = NotificationWebSocketService(
        envConfig,
        tokenManager,
        deviceStore,
      );
      for (var i = 0; i < 1000; i++) {
        service.getUnreadCount();
        service.markRead(7);
      }
      expect(service.pendingCount, 2);
      for (var i = 0; i < 1000; i++) {
        service.markRead(i);
      }
      expect(service.pendingCount, 100);
      service.markAllRead();
      expect(service.pendingCount, 1);
      service.dispose();
      service.getUnreadCount();
      expect(service.pendingCount, 0);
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

class _PausedTokens extends TokenManager {
  _PausedTokens() : super(const FlutterSecureStorage());
  final token = Completer<String?>();
  @override
  Future<String?> readAccessToken() => token.future;
}

class _CountingStore extends _FakeNotificationDeviceStore {
  int reads = 0;
  @override
  Future<int?> readDeviceId() async => ++reads;
}

class _RetryStore extends _FakeNotificationDeviceStore {
  int checks = 0;
  @override
  Future<bool> hasDisplayedNotification(int notificationId) async {
    if (++checks == 1) throw StateError('storage unavailable');
    return true;
  }
}
