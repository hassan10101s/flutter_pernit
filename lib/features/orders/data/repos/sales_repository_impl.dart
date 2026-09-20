import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/network/connection_checker.dart';
import '../../../../core/network/network_guard.dart';
import '../../domain/orders_domain.dart';
import '../datasources/sales_remote_data_source.dart';
import '../models/sales_order_detail_model.dart';
import '../models/sales_order_model.dart';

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
          items: page.items.map(salesOrderFromJson).toList(growable: false),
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
        salesOrderFromJson(await _remoteDataSource.fetchOrder(id)),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) async {
    final validation = validate<SalesOrder>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        salesOrderFromJson(
          await _remoteDataSource.createOrder(salesOrderPayload(draft)),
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
    final validation = validate<SalesOrder>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrder>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        salesOrderFromJson(
          await _remoteDataSource.updateOrder(id, salesOrderPayload(draft)),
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
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    final validation = validate<OrderPage<SalesOrderDetail>>(orderId > 0);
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
              .map(salesDetailFromJson)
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
    final validation = validate<SalesOrderDetail>(draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        salesDetailFromJson(
          await _remoteDataSource.createDetail(salesDetailPayload(draft)),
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
    final validation = validate<SalesOrderDetail>(id > 0 && draft.isValid);
    if (validation != null) {
      return validation;
    }
    final guard = await _ensureReady<SalesOrderDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        salesDetailFromJson(
          await _remoteDataSource.updateDetail(id, salesDetailPayload(draft)),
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
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) async {
    final validation = validate<SalesOrder>(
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
        salesOrderFromJson(
          await _remoteDataSource.updateOrder(id, {'status': status.trim()}),
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    return ensureNetwork<T>(_envConfig, _connectionChecker);
  }
}
