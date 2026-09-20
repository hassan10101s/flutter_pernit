import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/connection_checker.dart';
import '../../domain/production_domain.dart';
import '../datasources/production_lookup_remote_data_source.dart';
import '../datasources/production_order_remote_data_source.dart';
import '../models/production_mappers.dart';

class ProductionOrderRepositoryImpl implements ProductionOrderRepository {
  final ProductionOrderRemoteDataSource _orderRemoteDataSource;
  final ProductionLookupRemoteDataSource _lookupRemoteDataSource;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const ProductionOrderRepositoryImpl(
    this._orderRemoteDataSource,
    this._lookupRemoteDataSource,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<ProductionPage<ProductionOrder>>> loadOrders(
    ProductionOrderQuery query,
  ) async {
    final guard = await _ensureReady<ProductionPage<ProductionOrder>>();
    if (guard != null) {
      return guard;
    }

    try {
      final payload = await _orderRemoteDataSource.fetchOrders(query);
      return ApiSuccess(
        ProductionPage(
          items: payload.items
              .map(productionOrderFromJson)
              .toList(growable: false),
          page: query.page,
          totalCount: payload.totalCount,
          hasMore: payload.hasMore,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> loadOrder(int id) async {
    final validation = validate<ProductionOrder>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionOrderFromJson(await _orderRemoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> createOrder(
    ProductionOrderDraft draft,
  ) async {
    final validation = validate<ProductionOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionOrderFromJson(
          await _orderRemoteDataSource.createOrder(orderPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> updateOrder(
    int id,
    ProductionOrderDraft draft,
  ) async {
    final validation = validate<ProductionOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionOrderFromJson(
          await _orderRemoteDataSource.updateOrder(id, orderPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async {
    final validation = validate<bool>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }

    try {
      await _orderRemoteDataSource.deleteOrder(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionPage<ProductionMaterial>>> loadMaterials({
    required int orderId,
    required int page,
  }) async {
    final validation = validate<ProductionPage<ProductionMaterial>>(
      orderId > 0,
    );
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionPage<ProductionMaterial>>();
    if (guard != null) {
      return guard;
    }

    try {
      final payload = await _orderRemoteDataSource.fetchMaterials(
        orderId: orderId,
        page: page,
      );
      return ApiSuccess(
        ProductionPage(
          items: payload.items
              .map(productionMaterialFromJson)
              .toList(growable: false),
          page: page,
          totalCount: payload.totalCount,
          hasMore: payload.hasMore,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionMaterial>> createMaterial(
    ProductionMaterialDraft draft,
  ) async {
    final validation = validate<ProductionMaterial>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionMaterial>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionMaterialFromJson(
          await _orderRemoteDataSource.createMaterial(materialPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionMaterial>> updateMaterial(
    int id,
    ProductionMaterialDraft draft,
  ) async {
    final validation = validate<ProductionMaterial>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionMaterial>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionMaterialFromJson(
          await _orderRemoteDataSource.updateMaterial(
            id,
            materialPayload(draft),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteMaterial(int id) async {
    final validation = validate<bool>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }

    try {
      await _orderRemoteDataSource.deleteMaterial(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> reserveMaterials(
    ProductionOrder order,
  ) async {
    final validation = validate<ProductionOrder>(order.id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        productionOrderFromJson(
          await _orderRemoteDataSource.reserveMaterials(
            order.id,
            orderPayloadFromEntity(order),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> updateStatus(int id, String status) async {
    final validation = validate<ProductionOrder>(
      id > 0 && status.trim().isNotEmpty,
    );
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    final action = switch (status.trim()) {
      'in_progress' => 'start-production',
      'completed' => 'complete',
      'cancelled' => 'cancel',
      _ => null,
    };
    if (action == null) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      await _orderRemoteDataSource.performAction(id, action);
      return ApiSuccess(
        productionOrderFromJson(await _orderRemoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<List<ProductionLookup>>> searchProducts({String? search}) {
    return _fetchLookup(
      () => _lookupRemoteDataSource.searchProducts(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code'],
    );
  }

  @override
  Future<ApiResult<List<ProductionLookup>>> searchFormulas({String? search}) {
    return _fetchLookup(
      () => _lookupRemoteDataSource.searchFormulas(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code'],
    );
  }

  @override
  Future<ApiResult<List<ProductionLookup>>> searchWarehouses({String? search}) {
    return _fetchLookup(
      () => _lookupRemoteDataSource.searchWarehouses(search: search),
      labelKeys: const ['name'],
      subtitleKeys: const ['location'],
    );
  }

  @override
  Future<ApiResult<List<ProductionLookup>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(
      () => _lookupRemoteDataSource.searchReceivedRawMaterials(search: search),
      labelKeys: const ['raw_material_name', 'id'],
      subtitleKeys: const ['supplier_name', 'quantity_from_supplier'],
    );
  }

  Future<ApiResult<List<ProductionLookup>>> _fetchLookup(
    Future<List<Map<String, dynamic>>> Function() request, {
    required List<String> labelKeys,
    required List<String> subtitleKeys,
  }) async {
    final guard = await _ensureReady<List<ProductionLookup>>();
    if (guard != null) {
      return guard;
    }

    try {
      final payload = await request();
      return ApiSuccess(
        payload
            .map(
              (json) => lookupFromJson(
                json,
                labelKeys: labelKeys,
                subtitleKeys: subtitleKeys,
              ),
            )
            .where((item) => item.id > 0)
            .toList(growable: false),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    if (!_envConfig.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }

    if (!await _connectionChecker.hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }

    return null;
  }
}
