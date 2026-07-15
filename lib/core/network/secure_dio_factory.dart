import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../auth/auth_interceptor.dart';
import '../config/env_config.dart';
import 'idempotency_interceptor.dart';

class SecureDioFactory {
  final EnvConfig _envConfig;
  final AuthInterceptor _authInterceptor;
  final IdempotencyInterceptor _idempotencyInterceptor;

  const SecureDioFactory(
    this._envConfig,
    this._authInterceptor,
    this._idempotencyInterceptor,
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
    
    // Add logging interceptor only in debug mode
    if (kDebugMode) {
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          print('🚀 [Secure Request] ${options.method} ${options.uri}');
          print('📋 Headers: ${options.headers}');
          if (options.data != null) {
            print('📦 Request Data: ${options.data}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ [Secure Response] ${response.statusCode} ${response.requestOptions.uri}');
          print('📦 Response Data: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          print('❌ [Secure Error] ${error.requestOptions.uri}');
          print('📋 Status Code: ${error.response?.statusCode}');
          print('📦 Error Data: ${error.response?.data}');
          print('📋 Error Message: ${error.message}');
          handler.next(error);
        },
      ));
    }
    
    _authInterceptor.attach(dio);
    dio.interceptors.add(_authInterceptor);
    dio.interceptors.add(_idempotencyInterceptor);
    return dio;
  }
}
