import 'package:dio/dio.dart';

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../../domain/orders_domain.dart';
import '../helpers.dart';

abstract class PurchaseRemoteDataSource {
  Future<PagePayload> fetchOrders(PurchaseOrderQuery query);

  Future<Map<String, dynamic>> fetchOrder(int id);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data);

  Future<void> deleteOrder(int id);

  Future<PagePayload> fetchDetails({
    required int orderId,
    required int page,
  });

  Future<Map<String, dynamic>> createDetail(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateDetail(int id, Map<String, dynamic> data);

  Future<void> deleteDetail(int id);

  Future<Map<String, dynamic>> closeOrder(int id, {String? reason});

  Future<Map<String, dynamic>> reopenOrder(int id, {String? reason});
}

class DioPurchaseRemoteDataSource implements PurchaseRemoteDataSource {
  final Dio _dio;

  DioPurchaseRemoteDataSource(this._dio);

  CancelToken? _ordersToken;
  CancelToken? _detailsToken;

  @override
  Future<PagePayload> fetchOrders(PurchaseOrderQuery query) async {
    _ordersToken?.cancel();
    _ordersToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.purchaseOrders,
      queryParameters: {
        'page': query.page,
        'ordering': query.ordering,
        if (query.search != null && query.search!.trim().isNotEmpty)
          'search': query.search!.trim(),
        if (query.status != null && query.status!.trim().isNotEmpty)
          'status': query.status!.trim(),
        if (query.isClosed != null) 'is_closed': query.isClosed,
        if (query.includeClosed != null) 'include_closed': query.includeClosed,
        if (query.supplierId != null) 'supplier': query.supplierId,
        if (query.createdById != null) 'created_by': query.createdById,
        if (query.createdAfter != null)
          'created_at_after': query.createdAfter!.toUtc().toIso8601String(),
        if (query.createdBefore != null)
          'created_at_before': query.createdBefore!.toUtc().toIso8601String(),
        if (query.expectedAfter != null)
          'expected_date_after': formatDate(query.expectedAfter),
        if (query.expectedBefore != null)
          'expected_date_before': formatDate(query.expectedBefore),
      },
      cancelToken: _ordersToken,
    );

    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.purchaseOrders}$id/',
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrders,
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> updateOrder(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.purchaseOrders}$id/',
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<void> deleteOrder(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.purchaseOrders}$id/');
  }

  @override
  Future<PagePayload> fetchDetails({
    required int orderId,
    required int page,
  }) async {
    _detailsToken?.cancel();
    _detailsToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.purchaseOrderDetails,
      queryParameters: {
        'page': page,
        'ordering': '-id',
        'purchase_order': orderId,
      },
      cancelToken: _detailsToken,
    );

    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> createDetail(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrderDetails,
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> updateDetail(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.purchaseOrderDetails}$id/',
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<void> deleteDetail(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.purchaseOrderDetails}$id/');
  }

  @override
  Future<Map<String, dynamic>> closeOrder(int id, {String? reason}) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrderAction(id, 'close'),
      data: reasonPayload(reason),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> reopenOrder(int id, {String? reason}) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrderAction(id, 'reopen'),
      data: reasonPayload(reason),
    );
    return mapFromResponse(response.data);
  }
}
