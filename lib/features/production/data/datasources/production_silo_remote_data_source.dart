import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../models/production_silo_model.dart';

abstract class ProductionSiloRemoteDataSource {
  Future<PagePayload> fetchSilos({
    required int page,
    String? search,
    int? productionLine,
  });

  Future<ProductionSiloModel> fetchSilo(int id);

  Future<ProductionSiloModel> createSilo(ProductionSiloModel model);

  Future<ProductionSiloModel> updateSilo(int id, ProductionSiloModel model);

  Future<void> deleteSilo(int id);

  Future<PagePayload> fetchMovements(int siloId, {required int page});

  Future<PagePayload> fetchStockLayers(int siloId, {required int page});

  Future<ProductionSiloModel> transferSilo(int id, Map<String, dynamic> data);

  Future<SiloMovementModel> returnToWarehouse(int id, Map<String, dynamic> data);

  Future<SiloMovementModel> adjustStock(int id, Map<String, dynamic> data);
}

class DioProductionSiloRemoteDataSource implements ProductionSiloRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioProductionSiloRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchSilos({
    required int page,
    String? search,
    int? productionLine,
  }) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionSilos,
      queryParameters: {
        'page': page,
        'ordering': '-created_at',
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
        if (productionLine != null) 'production_line': productionLine,
      },
      cancelToken: _listToken,
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic> ? payload : <String, dynamic>{};
    final results = data['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = (data['count'] as num?)?.toInt() ?? items.length;
    final next = data['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<ProductionSiloModel> fetchSilo(int id) async {
    final response = await _dio.get<dynamic>('${ApiConstants.productionSilos}$id/');
    return ProductionSiloModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ProductionSiloModel> createSilo(ProductionSiloModel model) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionSilos,
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductionSiloModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ProductionSiloModel> updateSilo(int id, ProductionSiloModel model) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.productionSilos}$id/',
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductionSiloModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deleteSilo(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.productionSilos}$id/');
  }

  @override
  Future<PagePayload> fetchMovements(int siloId, {required int page}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.productionSiloMovements(siloId),
      queryParameters: {
        'page': page,
        'ordering': '-recorded_at',
      },
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic> ? payload : <String, dynamic>{};
    final results = data['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = (data['count'] as num?)?.toInt() ?? items.length;
    final next = data['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<PagePayload> fetchStockLayers(int siloId, {required int page}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.productionSiloStockLayers(siloId),
      queryParameters: {
        'page': page,
        'ordering': '-received_at',
      },
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic> ? payload : <String, dynamic>{};
    final results = data['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = (data['count'] as num?)?.toInt() ?? items.length;
    final next = data['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<ProductionSiloModel> transferSilo(int id, Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionSiloTransfer(id),
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductionSiloModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SiloMovementModel> returnToWarehouse(int id, Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionSiloReturnToWarehouse(id),
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return SiloMovementModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SiloMovementModel> adjustStock(int id, Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionSiloAdjustStock(id),
      data: data,
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return SiloMovementModel.fromJson(response.data as Map<String, dynamic>);
  }
}
