import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/auth/auth_interceptor.dart';
import 'package:flutter_pernit/core/auth/refresh_mutex.dart';
import 'package:flutter_pernit/core/auth/token_manager.dart';
import 'package:flutter_pernit/core/auth/token_pair.dart';
import 'package:flutter_pernit/core/auth/token_refresh_gateway.dart';

class _Tokens implements TokenManager, TokenRefreshGateway {
  String access = 'expired';
  @override
  Future<String?> readAccessToken() async => access;
  @override
  Future<String?> readRefreshToken() async => 'refresh';
  @override
  Future<TokenPair> refreshToken(String refreshToken) async =>
      const TokenPair(accessToken: 'fresh', refreshToken: 'new');
  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    access = accessToken;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Adapter implements HttpClientAdapter {
  final payloads = <String>[];
  final keys = <Object?>[];
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    payloads.add(await utf8.decoder.bind(requestStream!).join());
    keys.add(options.headers['Idempotency-Key']);
    return ResponseBody.fromString(
      '{}',
      options.headers['Authorization'] == 'Bearer fresh' ? 200 : 401,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test(
    '401 retries a scale ticket with the original photo, weight and operation key',
    () async {
      final adapter = _Adapter();
      final dio = Dio()..httpClientAdapter = adapter;
      final tokens = _Tokens();
      dio.interceptors.add(
        AuthInterceptor(tokens, tokens, RefreshMutex())..attach(dio),
      );
      final r = await dio.post(
        'http://localhost/record-scale-weight/',
        data: FormData.fromMap({
          'actual_scale_weight_kg': '1000',
          'weighbridge_image': MultipartFile.fromBytes(
            utf8.encode('scale-test'),
            filename: 'ticket.png',
          ),
        }),
        options: Options(headers: {'Idempotency-Key': 'same'}),
      );
      expect(r.statusCode, 200);
      expect(adapter.keys, ['same', 'same']);
      for (final body in adapter.payloads) {
        expect(body, contains('scale-test'));
        expect(body, contains('1000'));
      }
    },
  );
}
