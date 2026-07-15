import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class NotificationDeviceStore {
  Future<void> saveDeviceId(int deviceId);

  Future<int?> readDeviceId();

  Future<void> clearDeviceId();

  Future<bool> hasDisplayedNotification(int notificationId);

  Future<void> rememberDisplayedNotification(int notificationId);
}

class SecureNotificationDeviceStore implements NotificationDeviceStore {
  static const _deviceIdKey = 'notification_device_id';
  static const _displayedNotificationIdsKey = 'displayed_notification_ids';
  static const _maxDisplayedNotificationIds = 100;

  final FlutterSecureStorage _storage;

  const SecureNotificationDeviceStore(this._storage);

  @override
  Future<void> saveDeviceId(int deviceId) {
    return _storage.write(key: _deviceIdKey, value: deviceId.toString());
  }

  @override
  Future<int?> readDeviceId() async {
    final value = await _storage.read(key: _deviceIdKey);
    if (value == null || value.isEmpty) return null;
    return int.tryParse(value);
  }

  @override
  Future<void> clearDeviceId() {
    return _storage.delete(key: _deviceIdKey);
  }

  @override
  Future<bool> hasDisplayedNotification(int notificationId) async {
    final ids = await _readDisplayedNotificationIds();
    return ids.contains(notificationId);
  }

  @override
  Future<void> rememberDisplayedNotification(int notificationId) async {
    final ids = await _readDisplayedNotificationIds();
    ids.remove(notificationId);
    ids.insert(0, notificationId);
    final bounded = ids.take(_maxDisplayedNotificationIds).join(',');
    await _storage.write(key: _displayedNotificationIdsKey, value: bounded);
  }

  Future<List<int>> _readDisplayedNotificationIds() async {
    final value = await _storage.read(key: _displayedNotificationIdsKey);
    if (value == null || value.isEmpty) return <int>[];
    return value
        .split(',')
        .map(int.tryParse)
        .whereType<int>()
        .toList(growable: true);
  }
}
