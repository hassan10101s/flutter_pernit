import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/production_domain.dart';
import '../models/production_mappers.dart';

abstract class ProductionOrderRemoteDataSource {
  Future<PagePayload> fetchOrders(ProductionOrderQuery query);

  Future<Map<String, dynamic>> fetchOrder(int id);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data);

  Future<void> deleteOrder(int id);

  Future<PagePayload> fetchMaterials({required int orderId, required int page});

  Future<Map<String, dynamic>> createMaterial(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateMaterial(
    int id,
    Map<String, dynamic> data,
  );

  Future<void> deleteMaterial(int id);

  Future<Map<String, dynamic>> reserveMaterials(
    int orderId,
    Map<String, dynamic> data,
  );

  Future<void> performAction(int orderId, String action, {Object? data});
}

class DioProductionOrderRemoteDataSource
    implements ProductionOrderRemoteDataSource {
  final Dio _dio;

  DioProductionOrderRemoteDataSource(this._dio);

  CancelToken? _ordersToken;
  CancelToken? _materialsToken;

  @override
  Future<PagePayload> fetchOrders(ProductionOrderQuery query) async {
    _ordersToken?.cancel();
    _ordersToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrders,
      queryParameters: {
        'page': query.page,
        if (query.productionLine != null)
          'production_line': query.productionLine,
        'ordering': '-created_at',
        if (query.search != null && query.search!.trim().isNotEmpty)
          'search': query.search!.trim(),
        'summary': 'true',
        if (query.status == 'active')
          'active': 'true'
        else if (query.status != null && query.status!.trim().isNotEmpty)
          'status': query.status!.trim(),
      },
      cancelToken: _ordersToken,
    );

    return pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$id/',
    );
    return mapFromResponse(response.data);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionOrders,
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
    throw UnsupportedError(
      'Production orders are changed through explicit workflow actions.',
    );
  }

  @override
  Future<void> deleteOrder(int id) async {
    throw UnsupportedError(
      'Production orders are cancelled or aborted through workflow actions.',
    );
  }

  @override
  Future<PagePayload> fetchMaterials({
    required int orderId,
    required int page,
  }) async {
    _materialsToken?.cancel();
    _materialsToken = CancelToken();
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$orderId/',
      cancelToken: _materialsToken,
    );
    final order = response.data;
    if (order is! Map<String, dynamic>) {
      return const PagePayload(items: [], totalCount: 0, hasMore: false);
    }
    final items = <Map<String, dynamic>>[];
    for (final phase in maps(order['phases'])) {
      for (final requirement in maps(phase['material_requirements'])) {
        items.add({
          ...requirement,
          'production_order': orderId,
          'phase_id': phase['id'],
        });
      }
    }
    return PagePayload(items: items, totalCount: items.length, hasMore: false);
  }

  @override
  Future<Map<String, dynamic>> createMaterial(Map<String, dynamic> data) async {
    throw UnsupportedError(
      'Material requirements are created atomically from the formula.',
    );
  }

  @override
  Future<Map<String, dynamic>> updateMaterial(
    int id,
    Map<String, dynamic> data,
  ) async {
    throw UnsupportedError(
      'Material requirements are read-only in production orders.',
    );
  }

  @override
  Future<void> deleteMaterial(int id) async {
    throw UnsupportedError(
      'Material requirements are read-only in production orders.',
    );
  }

  @override
  Future<void> performAction(int orderId, String action, {Object? data}) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderAction(orderId, action),
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> reserveMaterials(
    int orderId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionOrderReserveMaterials(orderId),
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return mapFromResponse(response.data);
  }
}
