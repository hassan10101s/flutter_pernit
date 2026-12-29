import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'notification_device_store.dart';

/// Handles system-level (status-bar) local notifications.
class LocalNotificationService {
  final NotificationDeviceStore _deviceStore;

  LocalNotificationService(this._deviceStore);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'pernit_notifications';
  static const String _channelName = 'Pernit Notifications';
  static const String _channelDescription =
      'Notifications from Pernit ERP system';

  // The device store owns the bounded history. Only keep concurrent calls here.
  final _inFlight = <int>{};

  /// Must be called once before any notification is shown.
  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_stat_notification',
    );

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings);
  }

  /// Requests notification permission on Android 13+ (API 33).
  /// On older Android versions and iOS (handled in [init]) this is a no-op.
  Future<void> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  /// Shows a system-level notification. Skips if the same [id] was already shown.
  Future<void> showNotification(int id, String title, String message) async {
    if (!_inFlight.add(id)) return;
    try {
      if (await _deviceStore.hasDisplayedNotification(id)) return;

      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@drawable/ic_stat_notification',
      );

      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      );

      await _plugin.show(id, title, message, details);
      await _deviceStore.rememberDisplayedNotification(id);
    } finally {
      _inFlight.remove(id);
    }
  }
}
