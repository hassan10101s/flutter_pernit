import 'dart:io';

class SslPinningConfig {
  final bool Function(X509Certificate cert, String host, int port)? validator;

  const SslPinningConfig({this.validator});

  /// Default system certificate validation (trusts OS root CAs).
  static const SslPinningConfig strict = SslPinningConfig();

  /// Accepts all certificates — use for dev/staging only.
  static final SslPinningConfig allowAll = SslPinningConfig(
    validator: _allowAll,
  );

  static bool _allowAll(X509Certificate cert, String host, int port) => true;
}
