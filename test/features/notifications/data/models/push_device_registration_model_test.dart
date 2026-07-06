import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/features/notifications/data/models/push_device_registration_model.dart';

void main() {
  group('PushDeviceRegistrationRequest', () {
    test('toJson produces correct map', () {
      final request = PushDeviceRegistrationRequest(
        token: 'fcm-token-123',
        platform: 'android',
        environment: 'dev',
        appVersion: '1.0.0+1',
        locale: 'ar',
        timezone: 'Africa/Cairo',
      );

      final json = request.toJson();

      expect(json['token'], 'fcm-token-123');
      expect(json['platform'], 'android');
      expect(json['environment'], 'dev');
      expect(json['app_version'], '1.0.0+1');
      expect(json['locale'], 'ar');
      expect(json['timezone'], 'Africa/Cairo');
    });
  });

  group('PushDeviceRegistrationResponse', () {
    test('fromJson parses response correctly', () {
      final json = {
        'id': 12,
        'token_preview': 'fcm-t***',
        'platform': 'android',
        'environment': 'prod',
        'is_active': true,
        'app_version': '1.0.0+1',
        'locale': 'ar',
        'timezone': 'Africa/Cairo',
      };

      final response = PushDeviceRegistrationResponse.fromJson(json);

      expect(response.id, 12);
      expect(response.tokenPreview, 'fcm-t***');
      expect(response.platform, 'android');
      expect(response.environment, 'prod');
      expect(response.isActive, true);
      expect(response.appVersion, '1.0.0+1');
      expect(response.locale, 'ar');
      expect(response.timezone, 'Africa/Cairo');
    });

    test('fromJson handles string id', () {
      final response = PushDeviceRegistrationResponse.fromJson({
        'id': '12',
        'platform': 'android',
      });

      expect(response.id, 12);
      expect(response.platform, 'android');
    });

    test('fromJson throws when id is missing', () {
      final json = <String, dynamic>{};

      expect(
        () => PushDeviceRegistrationResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
