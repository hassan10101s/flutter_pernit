import 'package:dio/dio.dart';

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../../domain/orders_domain.dart';

abstract class SalesRemoteDataSource {
  Future<PagePayload> fetchOrders(SalesOrderQuery query);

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
}

class DioSalesRemoteDataSource implements SalesRemoteDataSource {
  final Dio _dio;

  DioSalesRemoteDataSource(this._dio);

  CancelToken? _ordersToken;
  CancelToken? _detailsToken;

  @override
  Future<PagePayload> fetchOrders(SalesOrderQuery query) async {
    _ordersToken?.cancel();
    _ordersToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.salesOrders,
      queryParameters: {
        'page': query.page,
        'ordering': '-created_at',
        if (query.search != null && query.search!.trim().isNotEmpty)
          'search': query.search!.trim(),
        if (query.status != null && query.status!.trim().isNotEmpty)
          'status': query.status!.trim(),
      },
      cancelToken: _ordersToken,
    );

    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>('${ApiConstants.salesOrders}$id/');
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesOrders,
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
    final response = await _dio.patch<dynamic>(
      '${ApiConstants.salesOrders}$id/',
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<void> deleteOrder(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.salesOrders}$id/');
  }

  @override
  Future<PagePayload> fetchDetails({
    required int orderId,
    required int page,
  }) async {
    _detailsToken?.cancel();
    _detailsToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.salesOrderDetails,
      queryParameters: {
        'page': page,
        'ordering': '-id',
        'sales_order': orderId,
      },
      cancelToken: _detailsToken,
    );

    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> createDetail(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesOrderDetails,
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
    final response = await _dio.patch<dynamic>(
      '${ApiConstants.salesOrderDetails}$id/',
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<void> deleteDetail(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.salesOrderDetails}$id/');
  }
}
