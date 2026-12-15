class EnvConfig {
  static const EnvConfig instance = EnvConfig._();

  const EnvConfig._();

  String get environmentName =>
      const String.fromEnvironment('ENV_NAME', defaultValue: 'dev');

  String get appVersion =>
      const String.fromEnvironment('APP_VERSION', defaultValue: '1.0.0+1');

  String get timezoneName => const String.fromEnvironment(
    'TIMEZONE_NAME',
    defaultValue: 'Africa/Cairo',
  );

  String get apiBaseUrl => const String.fromEnvironment('API_BASE_URL');

  String get wsBaseUrl => const String.fromEnvironment('WS_BASE_URL');

  bool get enableLogging =>
      const bool.fromEnvironment('ENABLE_LOGGING', defaultValue: true);

  bool get hasApiBaseUrl => apiBaseUrl.trim().isNotEmpty;

  /// Resolves a media path returned by the API (e.g. `/media/...`) to an
  /// absolute URL against [apiBaseUrl]. Already-absolute URLs pass through.
  String resolveMediaUrl(String? path, {String? baseUrl}) {
    final value = path?.trim() ?? '';
    if (value.isEmpty) return '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final base = (baseUrl ?? apiBaseUrl).trim();
    if (base.isEmpty) return value;
    return Uri.parse(base).resolve(value).toString();
  }
}
