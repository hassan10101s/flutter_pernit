import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../auth/auth_interceptor.dart';
import '../config/env_config.dart';
import '../security/ssl_pinning_config.dart';
import 'idempotency_interceptor.dart';

class SecureDioFactory {
  final EnvConfig _envConfig;
  final AuthInterceptor _authInterceptor;
  final IdempotencyInterceptor _idempotencyInterceptor;
  final SslPinningConfig _sslPinningConfig;

  const SecureDioFactory(
    this._envConfig,
    this._authInterceptor,
    this._idempotencyInterceptor,
    this._sslPinningConfig,
  );

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _envConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
        headers: const {'Accept': 'application/json'},
      ),
    );

    final adapter = dio.httpClientAdapter;
    if (adapter is IOHttpClientAdapter && _sslPinningConfig.validator != null) {
      adapter.createHttpClient = () {
        final client = HttpClient();
        client.badCertificateCallback = _sslPinningConfig.validator!;
        return client;
      };
    }

    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          logPrint: (Object obj) => debugPrint(obj.toString()),
        ),
      );
    } else {
      dio.interceptors.add(_crashlyticsInterceptor);
    }

    _authInterceptor.attach(dio);
    dio.interceptors.add(_authInterceptor);
    dio.interceptors.add(_idempotencyInterceptor);
    return dio;
  }

  static final Interceptor _crashlyticsInterceptor = InterceptorsWrapper(
    onError: (DioException error, ErrorInterceptorHandler handler) {
      final info = <String>[
        '${error.response?.statusCode} ${error.requestOptions.method} ${error.requestOptions.path}',
      ];
      if (error.response?.data is Map) {
        info.add('response: ${error.response?.data}');
      }
      FirebaseCrashlytics.instance.recordError(
        error,
        error.stackTrace,
        fatal: false,
        information: info,
      );
      handler.next(error);
    },
  );
}
