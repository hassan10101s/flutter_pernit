import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';

void main() {
  late Dio dio;
  late _RecordingAdapter adapter;
  late IdempotencyKeyFactory keyFactory;

  setUp(() {
    keyFactory = IdempotencyKeyFactory(random: Random(7));
    adapter = _RecordingAdapter();
    dio = Dio()..httpClientAdapter = adapter;
    dio.interceptors.add(IdempotencyInterceptor(keyFactory));
  });

  test('reuses one key for retries of the same logical operation', () async {
    final operation = keyFactory.startOperation();

    await dio.post<void>(
      '/v1/erp/production-orders/',
      options: operation.requestOptions,
    );
    await dio.post<void>(
      '/v1/erp/production-orders/',
      options: operation.requestOptions,
    );

    final keys = adapter.requests
        .map((request) => request.headers[IdempotencyInterceptor.headerName])
        .toList();
    expect(keys, [operation.key, operation.key]);
    expect(operation.key, matches(_uuidV4));
  });

  test('creates a distinct key for a new operation', () {
    expect(
      keyFactory.startOperation().key,
      isNot(keyFactory.startOperation().key),
    );
  });

  test('does not add a key unless the ERP write opts in', () async {
    await dio.post<void>('/v1/erp/production-orders/');
    await dio.get<void>(
      '/v1/erp/production-orders/',
      options: keyFactory.startOperation().requestOptions,
    );

    for (final request in adapter.requests) {
      expect(
        request.headers,
        isNot(contains(IdempotencyInterceptor.headerName)),
      );
    }
  });
}

final _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
