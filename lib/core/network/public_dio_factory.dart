import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/env_config.dart';

class PublicDioFactory {
  final EnvConfig _envConfig;

  const PublicDioFactory(this._envConfig);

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
          print('🚀 [Public Request] ${options.method} ${options.uri}');
          print('📋 Headers: ${options.headers}');
          if (options.data != null) {
            print('📦 Request Data: ${options.data}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ [Public Response] ${response.statusCode} ${response.requestOptions.uri}');
          print('📦 Response Data: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          print('❌ [Public Error] ${error.requestOptions.uri}');
          print('📋 Status Code: ${error.response?.statusCode}');
          print('📦 Error Data: ${error.response?.data}');
          print('📋 Error Message: ${error.message}');
          handler.next(error);
        },
      ));
    }
    
    return dio;
  }
}
