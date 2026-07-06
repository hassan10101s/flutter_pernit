class PushDeviceRegistrationRequest {
  final String token;
  final String platform;
  final String environment;
  final String appVersion;
  final String locale;
  final String timezone;

  const PushDeviceRegistrationRequest({
    required this.token,
    required this.platform,
    required this.environment,
    required this.appVersion,
    required this.locale,
    required this.timezone,
  });

  Map<String, dynamic> toJson() => {
    'token': token,
    'platform': platform,
    'environment': environment,
    'app_version': appVersion,
    'locale': locale,
    'timezone': timezone,
  };
}

class PushDeviceRegistrationResponse {
  final int id;
  final String? tokenPreview;
  final String platform;
  final String environment;
  final bool isActive;
  final String? appVersion;
  final String? locale;
  final String? timezone;
  final DateTime? lastSeenAt;
  final DateTime? createdAt;

  const PushDeviceRegistrationResponse({
    required this.id,
    this.tokenPreview,
    required this.platform,
    required this.environment,
    required this.isActive,
    this.appVersion,
    this.locale,
    this.timezone,
    this.lastSeenAt,
    this.createdAt,
  });

  factory PushDeviceRegistrationResponse.fromJson(Map<String, dynamic> json) {
    final id = _readRequiredInt(json['id'], 'id');
    return PushDeviceRegistrationResponse(
      id: id,
      tokenPreview: json['token_preview'] as String?,
      platform: json['platform'] as String? ?? '',
      environment: json['environment'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
      appVersion: json['app_version'] as String?,
      locale: json['locale'] as String?,
      timezone: json['timezone'] as String?,
      lastSeenAt: _tryParseDate(json['last_seen_at']),
      createdAt: _tryParseDate(json['created_at']),
    );
  }

  static int _readRequiredInt(dynamic value, String fieldName) {
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw FormatException('Invalid notification device $fieldName: $value');
  }

  static DateTime? _tryParseDate(dynamic value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
