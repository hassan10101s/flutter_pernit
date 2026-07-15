import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../domain/production_domain.dart';

class ProductionPagePayload {
  final List<Map<String, dynamic>> items;
  final int totalCount;
  final bool hasMore;

  const ProductionPagePayload({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });
}

abstract class ProductionOrderRemoteDataSource {
  Future<ProductionPagePayload> fetchOrders(ProductionOrderQuery query);

  Future<Map<String, dynamic>> fetchOrder(int id);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data);

  Future<void> deleteOrder(int id);

  Future<ProductionPagePayload> fetchMaterials({
    required int orderId,
    required int page,
  });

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
  Future<ProductionPagePayload> fetchOrders(ProductionOrderQuery query) async {
    _ordersToken?.cancel();
    _ordersToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrders,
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

    return _pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$id/',
    );
    return _mapFromResponse(response);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionOrders,
      data: data,
    );
    return _mapFromResponse(response);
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
  Future<ProductionPagePayload> fetchMaterials({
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
      return const ProductionPagePayload(
        items: [],
        totalCount: 0,
        hasMore: false,
      );
    }
    final items = <Map<String, dynamic>>[];
    for (final phase in _maps(order['phases'])) {
      for (final requirement in _maps(phase['material_requirements'])) {
        items.add({
          ...requirement,
          'production_order': orderId,
          'phase_id': phase['id'],
        });
      }
    }
    return ProductionPagePayload(
      items: items,
      totalCount: items.length,
      hasMore: false,
    );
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
    );
    return _mapFromResponse(response);
  }
}

abstract class ProductionLookupRemoteDataSource {
  Future<List<Map<String, dynamic>>> searchProducts({String? search});

  Future<List<Map<String, dynamic>>> searchFormulas({String? search});

  Future<List<Map<String, dynamic>>> searchWarehouses({String? search});

  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  });
}

class DioProductionLookupRemoteDataSource
    implements ProductionLookupRemoteDataSource {
  final Dio _dio;
  final Map<String, CancelToken> _tokens = {};

  DioProductionLookupRemoteDataSource(this._dio);

  @override
  Future<List<Map<String, dynamic>>> searchProducts({String? search}) {
    return _fetchLookup(ApiConstants.products, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchFormulas({String? search}) {
    return _fetchLookup(ApiConstants.formulas, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchWarehouses({String? search}) {
    return _fetchLookup(ApiConstants.warehouses, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(ApiConstants.receivedRawMaterials, search: search);
  }

  Future<List<Map<String, dynamic>>> _fetchLookup(
    String endpoint, {
    String? search,
  }) async {
    _tokens[endpoint]?.cancel();
    final token = CancelToken();
    _tokens[endpoint] = token;
    final response = await _dio.get<dynamic>(
      endpoint,
      queryParameters: {
        'page': 1,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
      cancelToken: token,
    );

    return _listFromPayload(response.data);
  }
}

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
              .map(_productionOrderFromJson)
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
    final validation = _validate<ProductionOrder>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionOrderFromJson(await _orderRemoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> createOrder(
    ProductionOrderDraft draft,
  ) async {
    final validation = _validate<ProductionOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionOrderFromJson(
          await _orderRemoteDataSource.createOrder(_orderPayload(draft)),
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
    final validation = _validate<ProductionOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionOrderFromJson(
          await _orderRemoteDataSource.updateOrder(id, _orderPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async {
    final validation = _validate<bool>(id > 0);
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
    final validation = _validate<ProductionPage<ProductionMaterial>>(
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
              .map(_productionMaterialFromJson)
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
    final validation = _validate<ProductionMaterial>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionMaterial>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionMaterialFromJson(
          await _orderRemoteDataSource.createMaterial(_materialPayload(draft)),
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
    final validation = _validate<ProductionMaterial>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionMaterial>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionMaterialFromJson(
          await _orderRemoteDataSource.updateMaterial(
            id,
            _materialPayload(draft),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteMaterial(int id) async {
    final validation = _validate<bool>(id > 0);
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
    final validation = _validate<ProductionOrder>(order.id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<ProductionOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _productionOrderFromJson(
          await _orderRemoteDataSource.reserveMaterials(
            order.id,
            _orderPayloadFromEntity(order),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionOrder>> updateStatus(int id, String status) async {
    final validation = _validate<ProductionOrder>(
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
        _productionOrderFromJson(await _orderRemoteDataSource.fetchOrder(id)),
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
              (json) => _lookupFromJson(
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

ApiFailure<T>? _validate<T>(bool valid) {
  if (valid) {
    return null;
  }

  return const ApiFailure(
    Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
  );
}

ProductionPagePayload _pageFromPayload(Object? payload) {
  if (payload is Map<String, dynamic>) {
    final results = payload['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = _readInt(payload, const ['count']) ?? items.length;
    final next = payload['next'];
    return ProductionPagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  final items = _listFromPayload(payload);
  return ProductionPagePayload(
    items: items,
    totalCount: items.length,
    hasMore: false,
  );
}

List<Map<String, dynamic>> _listFromPayload(Object? payload) {
  if (payload is List<dynamic>) {
    return payload.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  if (payload is Map<String, dynamic>) {
    final results = payload['results'];
    if (results is List<dynamic>) {
      return results.whereType<Map<String, dynamic>>().toList(growable: false);
    }
  }
  return const [];
}

Map<String, dynamic> _mapFromResponse(Response<dynamic> response) {
  final payload = response.data;
  if (payload is Map<String, dynamic>) {
    return payload;
  }

  throw DioException(
    requestOptions: response.requestOptions,
    response: response,
    message: 'Unexpected response format',
  );
}

ProductionLookup _lookupFromJson(
  Map<String, dynamic> json, {
  required List<String> labelKeys,
  required List<String> subtitleKeys,
}) {
  final id = _readInt(json, const ['id']) ?? 0;
  final label = _readFirstString(json, labelKeys) ?? id.toString();
  final subtitle = subtitleKeys
      .map((key) => _readString(json, key))
      .whereType<String>()
      .where((value) => value.trim().isNotEmpty && value.trim() != label)
      .join(' | ');

  return ProductionLookup(
    id: id,
    label: label,
    subtitle: subtitle.isEmpty ? null : subtitle,
    metadata: {
      for (final entry in json.entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    },
  );
}

ProductionOrder _productionOrderFromJson(Map<String, dynamic> json) {
  return ProductionOrder(
    id: _readInt(json, const ['id']) ?? 0,
    orderNo: _readString(json, 'order_no') ?? '',
    productId: _readInt(json, const ['product_name']) ?? 0,
    productName:
        _readString(json, 'product_name_name') ??
        _readString(json, 'product_name_label'),
    formulaId: _readInt(json, const ['formula']) ?? 0,
    formulaName: _readString(json, 'formula_name'),
    totalTons: _readString(json, 'total_tons') ?? '0',
    status: _readString(json, 'status') ?? 'planned',
    scheduledStart: _readDate(json, 'scheduled_start'),
    actualStart: _readDate(json, 'actual_start'),
    actualEnd: _readDate(json, 'actual_end'),
    warehouseFinishedGoodsId: _readInt(json, const [
      'warehouse_finished_goods',
    ]),
    warehouseFinishedGoodsName: _readString(
      json,
      'warehouse_finished_goods_name',
    ),
    createdAt: _readDate(json, 'created_at'),
    updatedAt: _readDate(json, 'updated_at'),
  );
}

ProductionMaterial _productionMaterialFromJson(Map<String, dynamic> json) {
  return ProductionMaterial(
    id: _readInt(json, const ['id']) ?? 0,
    productionOrderId: _readInt(json, const ['production_order']) ?? 0,
    receivedRawMaterialId:
        _readInt(json, const ['raw_material', 'raw_material_received']) ?? 0,
    rawMaterialName:
        _readString(json, 'raw_material_name') ??
        _readString(json, 'raw_material_detail') ??
        '',
    quantityTons:
        _readString(json, 'required_quantity_kg') ??
        _readString(json, 'quantity_tons'),
    createdAt: _readDate(json, 'created_at'),
    updatedAt: _readDate(json, 'updated_at'),
  );
}

List<Map<String, dynamic>> _maps(Object? value) {
  return value is List
      ? value.whereType<Map<String, dynamic>>().toList(growable: false)
      : const [];
}

Map<String, dynamic> _orderPayload(ProductionOrderDraft draft) {
  return {
    'product_name': draft.productId,
    'formula': draft.formulaId,
    'total_tons': draft.totalTons.trim(),
    'status': draft.status.trim(),
    'scheduled_start': _formatDateTime(draft.scheduledStart),
    'warehouse_finished_goods': draft.warehouseFinishedGoodsId,
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> _orderPayloadFromEntity(ProductionOrder order) {
  return {
    'product_name': order.productId,
    'formula': order.formulaId,
    'total_tons': order.totalTons,
    'status': order.status,
    'scheduled_start': _formatDateTime(order.scheduledStart),
    'warehouse_finished_goods': order.warehouseFinishedGoodsId,
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> _materialPayload(ProductionMaterialDraft draft) {
  return {
    'production_order': draft.productionOrderId,
    'raw_material_received': draft.receivedRawMaterialId,
    'quantity_tons': draft.quantityTons?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}

int? _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return null;
}

String? _readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String? _readFirstString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = _readString(json, key);
    if (value != null) {
      return value;
    }
  }
  return null;
}

DateTime? _readDate(Map<String, dynamic> json, String key) {
  final value = _readString(json, key);
  if (value == null) {
    return null;
  }
  return DateTime.tryParse(value);
}

String? _formatDateTime(DateTime? date) {
  if (date == null) {
    return null;
  }
  return date.toIso8601String();
}
