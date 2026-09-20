import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/network/connection_checker.dart';
import '../../../../core/network/network_guard.dart';
import '../../domain/orders_domain.dart';
import '../datasources/purchase_remote_data_source.dart';
import '../models/purchase_order_detail_model.dart';
import '../models/purchase_order_model.dart';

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
          items: page.items.map(purchaseOrderFromJson).toList(growable: false),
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
        purchaseOrderFromJson(await _remoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) async {
    final validation = validate<PurchaseOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        purchaseOrderFromJson(
          await _remoteDataSource.createOrder(purchaseOrderPayload(draft)),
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
    final validation = validate<PurchaseOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        purchaseOrderFromJson(
          await _remoteDataSource.updateOrder(id, purchaseOrderPayload(draft)),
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
    final validation = validate<OrderPage<PurchaseOrderDetail>>(orderId > 0);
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
              .map(purchaseDetailFromJson)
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
    final validation = validate<PurchaseOrderDetail>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        purchaseDetailFromJson(
          await _remoteDataSource.createDetail(purchaseDetailPayload(draft)),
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
    final validation = validate<PurchaseOrderDetail>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<PurchaseOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        purchaseDetailFromJson(
          await _remoteDataSource.updateDetail(
            id,
            purchaseDetailPayload(draft),
          ),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> deleteDetail(int id) async {
    final validation = validate<bool>(id > 0);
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
    final validation = validate<PurchaseOrder>(id > 0);
    if (validation != null) return validation;
    final guard = await _ensureReady<PurchaseOrder>();
    if (guard != null) return guard;
    try {
      return ApiSuccess(purchaseOrderFromJson(await request()));
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    return ensureNetwork<T>(_envConfig, _connectionChecker);
  }
}
