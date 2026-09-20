import 'dart:async';
import 'dart:io';

import '../config/env_config.dart';

abstract class ConnectionChecker {
  Future<bool> get hasConnection;
}

class RemoteConnectionChecker implements ConnectionChecker {
  final EnvConfig _envConfig;

  const RemoteConnectionChecker(this._envConfig);

  @override
  Future<bool> get hasConnection async {
    try {
      final uri = Uri.parse(_envConfig.apiBaseUrl);
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 5);
      try {
        final request = await client.headUrl(uri);
        request.followRedirects = false;
        final response = await request.close();
        return response.statusCode >= 200 && response.statusCode < 500;
      } finally {
        client.close(force: true);
      }
    } on Object {
      return false;
    }
  }
}
