import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/production_workflow_domain.dart';
import '../models/production_workflow_mappers.dart';

abstract class ProductionWorkflowRemoteDataSource {
  Future<Map<String, dynamic>> getOrigins({
    required bool returned,
    required int page,
  });

  Future<Map<String, dynamic>> getPacking({int? id});
  Future<void> postPacking(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  );
  Future<Map<String, dynamic>> getOrder(int id);
  Future<Map<String, dynamic>> getWorkflow(int id);
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);
  Future<List<Map<String, dynamic>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
    String? warehouseType,
  });
  Future<Map<String, dynamic>> getEligibleSources(
    int orderId,
    int requirementId,
    int page,
  );
  Future<void> reserve(int orderId, Map<String, dynamic> data);
  Future<void> deliver(int orderId, FormData data);
  Future<Map<String, dynamic>> getStandaloneSources(
    int siloId,
    int materialId,
    int page,
  );
  Future<Map<String, dynamic>> getMaterialAvailability(
    int orderId,
    int requirementId,
  );
  Future<void> loadSiloMaterial(int siloId, FormData data, String key);
  Future<void> consume(int orderId, Map<String, dynamic> data);
  Future<void> reverseConsumption(
    int orderId,
    int consumptionId,
    Map<String, dynamic> data,
  );
  Future<void> executeAction(
    int orderId,
    String action,
    Map<String, dynamic> data,
  );
}

class DioProductionWorkflowRemoteDataSource
    implements ProductionWorkflowRemoteDataSource {
  final Dio _dio;
  CancelToken? _detailToken;
  CancelToken? _workflowToken;
  CancelToken? _sourceToken;
  final Map<ProductionWorkflowLookupType, CancelToken> _lookupTokens = {};

  DioProductionWorkflowRemoteDataSource(this._dio);

  @override
  Future<Map<String, dynamic>> getOrigins({
    required bool returned,
    required int page,
  }) async {
    final response = await _dio.get<dynamic>(
      returned ? ApiConstants.productionReturns : ApiConstants.reworkLots,
      queryParameters: {'page': page},
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> getPacking({int? id}) async {
    final path = ApiConstants.packingSilos;
    return _map(
      (await _dio.get<dynamic>(id == null ? path : '$path$id/history/')).data,
    );
  }

  @override
  Future<void> postPacking(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  ) async {
    final path = ApiConstants.packingSilos;
    await _dio.post<dynamic>(
      id == null ? path : '$path$id/$action/',
      data: data,
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
  }

  @override
  Future<Map<String, dynamic>> getOrder(int id) async {
    _detailToken?.cancel();
    _detailToken = CancelToken();
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$id/',
      cancelToken: _detailToken,
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> getWorkflow(int id) async {
    _workflowToken?.cancel();
    _workflowToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrderWorkflow(id),
      cancelToken: _workflowToken,
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionOrders,
      data: data,
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<List<Map<String, dynamic>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
    String? warehouseType,
  }) async {
    _lookupTokens[type]?.cancel();
    final token = CancelToken();
    _lookupTokens[type] = token;
    final endpoint = switch (type) {
      ProductionWorkflowLookupType.products => ApiConstants.products,
      ProductionWorkflowLookupType.formulas => ApiConstants.formulas,
      ProductionWorkflowLookupType.productionLines =>
        ApiConstants.productionLines,
      ProductionWorkflowLookupType.warehouses => ApiConstants.warehouses,
      ProductionWorkflowLookupType.salesOrders => ApiConstants.salesOrders,
      ProductionWorkflowLookupType.packageSpecs =>
        ApiConstants.productPackageSpecs,
    };
    final isPackageSpecs = type == ProductionWorkflowLookupType.packageSpecs;
    final items = <Map<String, dynamic>>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<dynamic>(
        endpoint,
        queryParameters: {
          'page': page,
          if (isPackageSpecs) 'is_active': 'true',
          if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
          if (type == ProductionWorkflowLookupType.formulas)
            'status': 'approved',
          if (productId != null &&
              (type == ProductionWorkflowLookupType.formulas || isPackageSpecs))
            'product': productId,
          if (type == ProductionWorkflowLookupType.warehouses &&
              warehouseType != null)
            'warehouse_type': warehouseType,
        },
        cancelToken: token,
      );
      items.addAll(parseItems(response.data));
      // Package specs are filtered client-side by product (the endpoint
      // ignores the `product` filter), so only the first page could miss
      // this product's specs entirely; read every page. Other lookups
      // keep the single-page behavior.
      final hasMore =
          isPackageSpecs &&
          response.data is Map &&
          (response.data as Map)['next'] != null;
      if (!hasMore) return items;
      page++;
    }
  }

  @override
  Future<Map<String, dynamic>> getEligibleSources(
    int orderId,
    int requirementId,
    int page,
  ) async {
    _sourceToken?.cancel();
    _sourceToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrderEligibleMaterialSources(orderId),
      queryParameters: {'material_requirement': requirementId, 'page': page},
      cancelToken: _sourceToken,
    );
    return response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : {
            'count': (response.data as List?)?.length ?? 0,
            'results': response.data,
          };
  }

  @override
  Future<void> reserve(int orderId, Map<String, dynamic> data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderReserveMaterials(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> deliver(int orderId, FormData data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderMaterialDeliveries(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<Map<String, dynamic>> getStandaloneSources(
    int siloId,
    int materialId,
    int page,
  ) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.productionSiloLoadSources(siloId),
      queryParameters: {'raw_material': materialId, 'page': page},
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> getMaterialAvailability(
    int orderId,
    int requirementId,
  ) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.productionMaterialAvailability(orderId),
      queryParameters: {'material_requirement': requirementId},
    );
    return _map(response.data);
  }

  @override
  Future<void> loadSiloMaterial(int siloId, FormData data, String key) async {
    await _dio.post<dynamic>(
      ApiConstants.productionSiloLoadMaterial(siloId),
      data: data,
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
  }

  @override
  Future<void> consume(int orderId, Map<String, dynamic> data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderMaterialConsumptions(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> reverseConsumption(
    int orderId,
    int consumptionId,
    Map<String, dynamic> data,
  ) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderReverseConsumption(orderId, consumptionId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> executeAction(
    int orderId,
    String action,
    Map<String, dynamic> data,
  ) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderAction(orderId, action),
      data: data,
      options: _idempotent(),
    );
  }

  Options _idempotent() =>
      Options(extra: const {IdempotencyInterceptor.requiredExtraKey: true});

  Map<String, dynamic> _map(Object? value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Expected object response');
  }
}
