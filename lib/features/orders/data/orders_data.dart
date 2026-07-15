import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../domain/orders_domain.dart';

class OrderPagePayload {
  final List<Map<String, dynamic>> items;
  final int totalCount;
  final bool hasMore;

  const OrderPagePayload({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });
}

abstract class OrderLookupRemoteDataSource {
  Future<List<Map<String, dynamic>>> searchSuppliers({String? search});

  Future<List<Map<String, dynamic>>> searchCustomers({String? search});

  Future<List<Map<String, dynamic>>> searchRawMaterials({String? search});

  Future<List<Map<String, dynamic>>> searchProducts({String? search});

  Future<List<Map<String, dynamic>>> searchWarehouses({String? search});

  Future<List<Map<String, dynamic>>> searchFormulas({String? search});

  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  });

  Future<List<Map<String, dynamic>>> searchUnits({String? search});
}

class DioOrderLookupRemoteDataSource implements OrderLookupRemoteDataSource {
  final Dio _dio;
  final Map<String, CancelToken> _tokens = {};

  DioOrderLookupRemoteDataSource(this._dio);

  @override
  Future<List<Map<String, dynamic>>> searchSuppliers({String? search}) {
    return _fetchLookup(ApiConstants.suppliers, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchCustomers({String? search}) {
    return _fetchLookup(ApiConstants.customers, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchRawMaterials({String? search}) {
    return _fetchLookup(ApiConstants.rawMaterials, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchProducts({String? search}) {
    return _fetchLookup(ApiConstants.products, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchWarehouses({String? search}) {
    return _fetchLookup(ApiConstants.warehouses, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchFormulas({String? search}) {
    return _fetchLookup(ApiConstants.formulas, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(ApiConstants.receivedRawMaterials, search: search);
  }

  @override
  Future<List<Map<String, dynamic>>> searchUnits({String? search}) {
    return _fetchLookup(ApiConstants.units, search: search);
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

abstract class PurchaseRemoteDataSource {
  Future<OrderPagePayload> fetchOrders(PurchaseOrderQuery query);

  Future<Map<String, dynamic>> fetchOrder(int id);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data);

  Future<void> deleteOrder(int id);

  Future<OrderPagePayload> fetchDetails({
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
  Future<OrderPagePayload> fetchOrders(PurchaseOrderQuery query) async {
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
          'expected_date_after': _formatDate(query.expectedAfter),
        if (query.expectedBefore != null)
          'expected_date_before': _formatDate(query.expectedBefore),
      },
      cancelToken: _ordersToken,
    );

    return _pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.purchaseOrders}$id/',
    );
    return _mapFromResponse(response);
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
    return _mapFromResponse(response);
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
    return _mapFromResponse(response);
  }

  @override
  Future<void> deleteOrder(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.purchaseOrders}$id/');
  }

  @override
  Future<OrderPagePayload> fetchDetails({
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

    return _pageFromPayload(response.data);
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
    return _mapFromResponse(response);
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
    return _mapFromResponse(response);
  }

  @override
  Future<void> deleteDetail(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.purchaseOrderDetails}$id/');
  }

  @override
  Future<Map<String, dynamic>> closeOrder(int id, {String? reason}) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrderAction(id, 'close'),
      data: _reasonPayload(reason),
    );
    return _mapFromResponse(response);
  }

  @override
  Future<Map<String, dynamic>> reopenOrder(int id, {String? reason}) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseOrderAction(id, 'reopen'),
      data: _reasonPayload(reason),
    );
    return _mapFromResponse(response);
  }
}

abstract class SalesRemoteDataSource {
  Future<OrderPagePayload> fetchOrders(SalesOrderQuery query);

  Future<Map<String, dynamic>> fetchOrder(int id);

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateOrder(int id, Map<String, dynamic> data);

  Future<void> deleteOrder(int id);

  Future<OrderPagePayload> fetchDetails({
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
  Future<OrderPagePayload> fetchOrders(SalesOrderQuery query) async {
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

    return _pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> fetchOrder(int id) async {
    final response = await _dio.get<dynamic>('${ApiConstants.salesOrders}$id/');
    return _mapFromResponse(response);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesOrders,
      data: data,
    );
    return _mapFromResponse(response);
  }

  @override
  Future<Map<String, dynamic>> updateOrder(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch<dynamic>(
      '${ApiConstants.salesOrders}$id/',
      data: data,
    );
    return _mapFromResponse(response);
  }

  @override
  Future<void> deleteOrder(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.salesOrders}$id/');
  }

  @override
  Future<OrderPagePayload> fetchDetails({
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

    return _pageFromPayload(response.data);
  }

  @override
  Future<Map<String, dynamic>> createDetail(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesOrderDetails,
      data: data,
    );
    return _mapFromResponse(response);
  }

  @override
  Future<Map<String, dynamic>> updateDetail(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.patch<dynamic>(
      '${ApiConstants.salesOrderDetails}$id/',
      data: data,
    );
    return _mapFromResponse(response);
  }

  @override
  Future<void> deleteDetail(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.salesOrderDetails}$id/');
  }
}

class OrderLookupRepositoryImpl implements OrderLookupRepository {
  final OrderLookupRemoteDataSource _remoteDataSource;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const OrderLookupRepositoryImpl(
    this._remoteDataSource,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchSuppliers(search: search),
      labelKeys: const ['name'],
      subtitleKeys: const ['phone', 'mail'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchCustomers(search: search),
      labelKeys: const ['name'],
      subtitleKeys: const ['phone', 'mail'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchRawMaterials(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code', 'category_name', 'base_unit_name'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchProducts(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchWarehouses(search: search),
      labelKeys: const ['name'],
      subtitleKeys: const ['location'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchFormulas(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({
    String? search,
  }) {
    return _fetchLookup(
      () => _remoteDataSource.searchReceivedRawMaterials(search: search),
      labelKeys: const ['raw_material_name', 'id'],
      subtitleKeys: const ['supplier_name', 'quantity_from_supplier'],
    );
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) {
    return _fetchLookup(
      () => _remoteDataSource.searchUnits(search: search),
      labelKeys: const ['name', 'short_code'],
      subtitleKeys: const ['short_code'],
    );
  }

  Future<ApiResult<List<OrderLookup>>> _fetchLookup(
    Future<List<Map<String, dynamic>>> Function() request, {
    required List<String> labelKeys,
    required List<String> subtitleKeys,
  }) async {
    final guard = await _ensureReady<List<OrderLookup>>();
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

class PurchaseRepositoryImpl implements PurchaseRepository {
  final PurchaseRemoteDataSource _remoteDataSource;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const PurchaseRepositoryImpl(
    this._remoteDataSource,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  ) async {
    final guard = await _ensureReady<OrderPage<PurchaseOrder>>();
    if (guard != null) {
      return guard;
    }

    try {
      final page = await _remoteDataSource.fetchOrders(query);
      return ApiSuccess(
        OrderPage(
          items: page.items.map(_purchaseOrderFromJson).toList(growable: false),
          page: query.page,
          totalCount: page.totalCount,
          hasMore: page.hasMore,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) async {
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _purchaseOrderFromJson(await _remoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) async {
    final validation = _validate<PurchaseOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _purchaseOrderFromJson(
          await _remoteDataSource.createOrder(_purchaseOrderPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  ) async {
    final validation = _validate<PurchaseOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _purchaseOrderFromJson(
          await _remoteDataSource.updateOrder(id, _purchaseOrderPayload(draft)),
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
      await _remoteDataSource.deleteOrder(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    final validation = _validate<OrderPage<PurchaseOrderDetail>>(orderId > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<OrderPage<PurchaseOrderDetail>>();
    if (guard != null) {
      return guard;
    }

    try {
      final payload = await _remoteDataSource.fetchDetails(
        orderId: orderId,
        page: page,
      );
      return ApiSuccess(
        OrderPage(
          items: payload.items
              .map(_purchaseDetailFromJson)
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
  Future<ApiResult<PurchaseOrderDetail>> createDetail(
    PurchaseOrderDetailDraft draft,
  ) async {
    final validation = _validate<PurchaseOrderDetail>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _purchaseDetailFromJson(
          await _remoteDataSource.createDetail(_purchaseDetailPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrderDetail>> updateDetail(
    int id,
    PurchaseOrderDetailDraft draft,
  ) async {
    final validation = _validate<PurchaseOrderDetail>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _purchaseDetailFromJson(
          await _remoteDataSource.updateDetail(
            id,
            _purchaseDetailPayload(draft),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteDetail(int id) async {
    final validation = _validate<bool>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }

    try {
      await _remoteDataSource.deleteDetail(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) {
    return _performOrderAction(
      id,
      () => _remoteDataSource.closeOrder(id, reason: reason),
    );
  }

  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) {
    return _performOrderAction(
      id,
      () => _remoteDataSource.reopenOrder(id, reason: reason),
    );
  }

  Future<ApiResult<PurchaseOrder>> _performOrderAction(
    int id,
    Future<Map<String, dynamic>> Function() request,
  ) async {
    final validation = _validate<PurchaseOrder>(id > 0);
    if (validation != null) return validation;
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) return guard;
    try {
      return ApiSuccess(_purchaseOrderFromJson(await request()));
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    return _ensureNetwork<T>(_envConfig, _connectionChecker);
  }
}

class SalesRepositoryImpl implements SalesRepository {
  final SalesRemoteDataSource _remoteDataSource;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const SalesRepositoryImpl(
    this._remoteDataSource,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(
    SalesOrderQuery query,
  ) async {
    final guard = await _ensureReady<OrderPage<SalesOrder>>();
    if (guard != null) {
      return guard;
    }

    try {
      final page = await _remoteDataSource.fetchOrders(query);
      return ApiSuccess(
        OrderPage(
          items: page.items.map(_salesOrderFromJson).toList(growable: false),
          page: query.page,
          totalCount: page.totalCount,
          hasMore: page.hasMore,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) async {
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesOrderFromJson(await _remoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) async {
    final validation = _validate<SalesOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesOrderFromJson(
          await _remoteDataSource.createOrder(_salesOrderPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrder>> updateOrder(
    int id,
    SalesOrderDraft draft,
  ) async {
    final validation = _validate<SalesOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesOrderFromJson(
          await _remoteDataSource.updateOrder(id, _salesOrderPayload(draft)),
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
      await _remoteDataSource.deleteOrder(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    final validation = _validate<OrderPage<SalesOrderDetail>>(orderId > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<OrderPage<SalesOrderDetail>>();
    if (guard != null) {
      return guard;
    }

    try {
      final payload = await _remoteDataSource.fetchDetails(
        orderId: orderId,
        page: page,
      );
      return ApiSuccess(
        OrderPage(
          items: payload.items
              .map(_salesDetailFromJson)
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
  Future<ApiResult<SalesOrderDetail>> createDetail(
    SalesOrderDetailDraft draft,
  ) async {
    final validation = _validate<SalesOrderDetail>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesDetailFromJson(
          await _remoteDataSource.createDetail(_salesDetailPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(
    int id,
    SalesOrderDetailDraft draft,
  ) async {
    final validation = _validate<SalesOrderDetail>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesDetailFromJson(
          await _remoteDataSource.updateDetail(id, _salesDetailPayload(draft)),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteDetail(int id) async {
    final validation = _validate<bool>(id > 0);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }

    try {
      await _remoteDataSource.deleteDetail(id);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) async {
    final validation = _validate<SalesOrder>(
      id > 0 && status.trim().isNotEmpty,
    );
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        _salesOrderFromJson(
          await _remoteDataSource.updateOrder(id, {'status': status.trim()}),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    return _ensureNetwork<T>(_envConfig, _connectionChecker);
  }
}

Future<ApiFailure<T>?> _ensureNetwork<T>(
  EnvConfig envConfig,
  ConnectionChecker connectionChecker,
) async {
  if (!envConfig.hasApiBaseUrl) {
    return const ApiFailure(
      Failure(
        code: FailureCode.unknown,
        messageKey: 'failureConfigurationMissing',
      ),
    );
  }

  if (!await connectionChecker.hasConnection) {
    return const ApiFailure(
      Failure(code: FailureCode.internetRequired, messageKey: 'failureNetwork'),
    );
  }

  return null;
}

ApiFailure<T>? _validate<T>(bool valid) {
  if (valid) {
    return null;
  }

  return const ApiFailure(
    Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
  );
}

OrderPagePayload _pageFromPayload(Object? payload) {
  if (payload is Map<String, dynamic>) {
    final results = payload['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = _readInt(payload, const ['count']) ?? items.length;
    final next = payload['next'];
    return OrderPagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  final items = _listFromPayload(payload);
  return OrderPagePayload(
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

OrderLookup _lookupFromJson(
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

  return OrderLookup(
    id: id,
    label: label,
    subtitle: subtitle.isEmpty ? null : subtitle,
    metadata: {
      for (final entry in json.entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    },
  );
}

PurchaseOrder _purchaseOrderFromJson(Map<String, dynamic> json) {
  return PurchaseOrder(
    id: _readInt(json, const ['id']) ?? 0,
    supplierId: _readInt(json, const ['supplier']) ?? 0,
    supplierName: _readString(json, 'supplier_name') ?? '',
    status: _readString(json, 'status') ?? 'draft',
    expectedDate: _readDate(json, 'expected_date'),
    totalAmount: _readString(json, 'total_amount') ?? '0',
    totalQuantity: _readString(json, 'total_quantity') ?? '0',
    notes: _readString(json, 'notes'),
    isClosed: json['is_closed'] == true,
    closedAt: _readDateTime(json, 'closed_at'),
    closedByUsername: _readString(json, 'closed_by_username'),
    closeReason: _readString(json, 'close_reason'),
    createdById: _readInt(json, const ['created_by']),
    createdByUsername: _readString(json, 'created_by_username'),
    createdAt: _readDateTime(json, 'created_at'),
    updatedAt: _readDateTime(json, 'updated_at'),
  );
}

PurchaseOrderDetail _purchaseDetailFromJson(Map<String, dynamic> json) {
  return PurchaseOrderDetail(
    id: _readInt(json, const ['id']) ?? 0,
    purchaseOrderId: _readInt(json, const ['purchase_order']) ?? 0,
    rawMaterialId: _readInt(json, const ['raw_material']) ?? 0,
    rawMaterialName: _readString(json, 'raw_material_name') ?? '',
    unitId: _readInt(json, const ['unit']) ?? 0,
    unitName: _readString(json, 'unit_name') ?? '',
    quantity: _readString(json, 'quantity') ?? '0',
    receivedQuantity: _readString(json, 'received_quantity') ?? '0',
    available: _readString(json, 'available') ?? '0',
    priceUnit: _readString(json, 'price_unit'),
    supplierName: _readString(json, 'supplier_name'),
    purchaseOrderIsClosed: json['purchase_order_is_closed'] == true,
  );
}

SalesOrder _salesOrderFromJson(Map<String, dynamic> json) {
  return SalesOrder(
    id: _readInt(json, const ['id']) ?? 0,
    orderNo: _readString(json, 'order_no') ?? '',
    customerId: _readInt(json, const ['customer']) ?? 0,
    customerName: _readString(json, 'customer_name') ?? '',
    warehouseSourceId: _readInt(json, const ['warehouse_source']) ?? 0,
    warehouseSourceName: _readString(json, 'warehouse_source_name'),
    status: _readString(json, 'status') ?? 'draft',
    deliveryDate: _readDate(json, 'delivery_date'),
    totalOrdered: _readString(json, 'total_ordered'),
    totalLoaded: _readString(json, 'total_loaded'),
    notes: _readString(json, 'notes'),
    createdAt: _readDateTime(json, 'created_at'),
    updatedAt: _readDateTime(json, 'updated_at'),
  );
}

SalesOrderDetail _salesDetailFromJson(Map<String, dynamic> json) {
  return SalesOrderDetail(
    id: _readInt(json, const ['id']) ?? 0,
    salesOrderId: _readInt(json, const ['sales_order']) ?? 0,
    productId: _readInt(json, const ['product']) ?? 0,
    productName:
        _readString(json, 'raw_material_name') ??
        _readString(json, 'product_name') ??
        '',
    quantity: _readString(json, 'quantity') ?? '0',
    loadedQuantity: _readString(json, 'loaded_quantity') ?? '0',
    priceUnit: _readString(json, 'price_unit'),
  );
}

Map<String, dynamic> _purchaseOrderPayload(PurchaseOrderDraft draft) {
  return {
    'supplier': draft.supplierId,
    'status': draft.status,
    'expected_date': _formatDate(draft.expectedDate),
    'notes': draft.notes?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> _reasonPayload(String? reason) {
  final normalized = reason?.trim();
  return {
    if (normalized != null && normalized.isNotEmpty) 'reason': normalized,
  };
}

Map<String, dynamic> _purchaseDetailPayload(PurchaseOrderDetailDraft draft) {
  return {
    'purchase_order': draft.purchaseOrderId,
    'raw_material': draft.rawMaterialId,
    'quantity': draft.quantity.trim(),
    'unit': draft.unitId,
    'price_unit': draft.priceUnit?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> _salesOrderPayload(SalesOrderDraft draft) {
  return {
    'order_no': draft.orderNo.trim(),
    'customer': draft.customerId,
    'warehouse_source': draft.warehouseSourceId,
    'status': draft.status.trim(),
    'delivery_date': _formatDate(draft.deliveryDate),
    'total_ordered': draft.totalOrdered?.trim(),
    'total_loaded': draft.totalLoaded?.trim(),
    'notes': draft.notes?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> _salesDetailPayload(SalesOrderDetailDraft draft) {
  return {
    'sales_order': draft.salesOrderId,
    'product': draft.productId,
    'quantity': draft.quantity.trim(),
    'loaded_quantity': draft.loadedQuantity?.trim(),
    'price_unit': draft.priceUnit?.trim(),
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

DateTime? _readDateTime(Map<String, dynamic> json, String key) {
  return _readDate(json, key);
}

String? _formatDate(DateTime? date) {
  if (date == null) {
    return null;
  }
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
