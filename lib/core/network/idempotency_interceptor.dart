import 'dart:math';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

import 'api_constants.dart';

class IdempotencyKeyFactory {
  final Random _random;

  IdempotencyKeyFactory({Random? random}) : _random = random ?? Random.secure();

  IdempotencyOperation startOperation() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return IdempotencyOperation._(
      '${hex.substring(0, 8)}-'
      '${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-'
      '${hex.substring(20)}',
    );
  }
}

class IdempotencyOperation extends Equatable {
  final String key;

  const IdempotencyOperation._(this.key);

  /// Options for every attempt of the same logical operation.
  ///
  /// Reuse this operation when the user retries the same submission. Start a
  /// new operation only after the input represents a new ERP transaction.
  Options get requestOptions => Options(
    extra: {
      IdempotencyInterceptor.requiredExtraKey: true,
      IdempotencyInterceptor.valueExtraKey: key,
    },
  );

  @override
  List<Object?> get props => [key];
}

class IdempotencyInterceptor extends Interceptor {
  static const headerName = 'Idempotency-Key';
  static const requiredExtraKey = 'requiresIdempotency';
  static const valueExtraKey = 'idempotencyKey';

  final IdempotencyKeyFactory _keyFactory;

  IdempotencyInterceptor(this._keyFactory);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_requiresKey(options)) {
      handler.next(options);
      return;
    }

    final existingHeader = options.headers[headerName]?.toString().trim();
    final extraValue = options.extra[valueExtraKey]?.toString().trim();
    final key = existingHeader?.isNotEmpty == true
        ? existingHeader!
        : extraValue?.isNotEmpty == true
        ? extraValue!
        : _keyFactory.startOperation().key;

    options.headers[headerName] = key;
    options.extra[valueExtraKey] = key;
    handler.next(options);
  }

  bool _requiresKey(RequestOptions options) {
    if (options.extra[requiredExtraKey] != true ||
        !options.path.startsWith(ApiConstants.erpBasePath)) {
      return false;
    }
    return const {
      'POST',
      'PUT',
      'PATCH',
    }.contains(options.method.toUpperCase());
  }
}
