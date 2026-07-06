import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class NotificationDeviceStore {
  Future<void> saveDeviceId(int deviceId);

  Future<int?> readDeviceId();

  Future<void> clearDeviceId();
}

class SecureNotificationDeviceStore implements NotificationDeviceStore {
  static const _deviceIdKey = 'notification_device_id';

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
}
