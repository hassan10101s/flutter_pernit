import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/core/network/idempotency_interceptor.dart';
import 'package:flutter_pernit/features/orders/data/orders_data.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';

void main() {
  test('purchase list sends every server-side filter', () async {
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.purchaseOrders: const {'count': 0, 'results': []},
      },
    );
    final source = DioPurchaseRemoteDataSource(_dioWith(adapter));

    await source.fetchOrders(
      PurchaseOrderQuery(
        page: 3,
        search: 'corn',
        status: 'ordered',
        isClosed: false,
        includeClosed: true,
        supplierId: 7,
        createdById: 5,
        createdAfter: DateTime.utc(2026, 7, 1),
        createdBefore: DateTime.utc(2026, 7, 14),
        expectedAfter: DateTime(2026, 7, 20),
        expectedBefore: DateTime(2026, 7, 30),
        ordering: 'expected_date',
      ),
    );

    expect(adapter.requests.single.queryParameters, {
      'page': 3,
      'ordering': 'expected_date',
      'search': 'corn',
      'status': 'ordered',
      'is_closed': false,
      'include_closed': true,
      'supplier': 7,
      'created_by': 5,
      'created_at_after': '2026-07-01T00:00:00.000Z',
      'created_at_before': '2026-07-14T00:00:00.000Z',
      'expected_date_after': '2026-07-20',
      'expected_date_before': '2026-07-30',
    });
  });

  test('purchase writes use contract methods and idempotency', () async {
    final orderPath = '${ApiConstants.purchaseOrders}8/';
    final linePath = '${ApiConstants.purchaseOrderDetails}12/';
    final adapter = _RecordingAdapter(
      payloads: {
        ApiConstants.purchaseOrders: const {'id': 8},
        orderPath: const {'id': 8},
        ApiConstants.purchaseOrderDetails: const {'id': 12},
        linePath: const {'id': 12},
      },
    );
    final source = DioPurchaseRemoteDataSource(_dioWith(adapter));

    await source.createOrder(const {'supplier': 7, 'status': 'draft'});
    await source.updateOrder(8, const {'supplier': 7, 'status': 'ordered'});
    await source.createDetail(const {
      'purchase_order': 8,
      'raw_material': 3,
      'quantity': '10',
    });
    await source.updateDetail(12, const {
      'purchase_order': 8,
      'raw_material': 3,
      'quantity': '12',
    });

    expect(adapter.requests.map((request) => request.method), [
      'POST',
      'PUT',
      'POST',
      'PUT',
    ]);
    for (final request in adapter.requests) {
      expect(request.extra[IdempotencyInterceptor.requiredExtraKey], isTrue);
    }
  });
}

Dio _dioWith(HttpClientAdapter adapter) {
  return Dio(BaseOptions(baseUrl: 'https://pernit.test'))
    ..httpClientAdapter = adapter;
}

class _RecordingAdapter implements HttpClientAdapter {
  final Map<String, Object?> payloads;
  final requests = <RequestOptions>[];

  _RecordingAdapter({required this.payloads});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(payloads[options.path] ?? const {}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
