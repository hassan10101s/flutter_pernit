import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/network/connection_checker.dart';
import '../../../../core/network/network_guard.dart';
import '../../domain/orders_domain.dart';
import '../datasources/order_lookup_remote_data_source.dart';
import '../models/order_lookup_model.dart';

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
    return ensureNetwork<T>(_envConfig, _connectionChecker);
  }
}
