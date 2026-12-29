import '../../../core/value_objects/erp_decimal.dart';
import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/helpers/json_helpers.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../../../core/network/network_guard.dart';
import '../domain/bulk_raw_sale.dart';

class BulkRawSaleRemoteDataSource {
  final Dio _dio;

  const BulkRawSaleRemoteDataSource(this._dio);

  Future<List<BulkStockSource>> sources(int material, int warehouse) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${ApiConstants.warehouseOps}raw-sources/',
      queryParameters: {'raw_material': material, 'warehouse': warehouse},
    );
    final rows = response.data?['results'];
    if (rows is! List) throw const FormatException();
    final sources = <BulkStockSource>[];
    for (final item in rows.whereType<Map>()) {
      final id = readInt(item['id']);
      final kg = ErpDecimal.tryParse(item['available_quantity_kg']?.toString());
      if (id == null ||
          id <= 0 ||
          kg == null ||
          !kg.isPositive ||
          readInt(item['warehouse']) != warehouse ||
          readInt(item['material_id']) != material) {
        continue;
      }
      sources.add(
        BulkStockSource(
          id,
          [item['code'], item['name']].whereType<String>().join(' • '),
          kg,
        ),
      );
    }
    return sources;
  }

  Future<BulkRawSaleReceipt> submit(BulkRawSaleDraft draft, String key) async {
    final form = FormData.fromMap({
      'customer': draft.customerId,
      'raw_material': draft.materialId,
      'warehouse': draft.warehouseId,
      'storage_silo': ?draft.siloId,
      'quantity': draft.quantity.toJson(),
      'unit': draft.unit.name,
      'vehicle_no': draft.vehicle.trim(),
      'driver_name': draft.driver.trim(),
      'reason': draft.reason.trim(),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      '${ApiConstants.warehouseOps}request-raw/',
      data: form,
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
    final number = readString(response.data?['number']);
    if (number == null || number.isEmpty) throw const FormatException();
    return BulkRawSaleReceipt(number: number);
  }
}

class BulkRawSaleRepositoryImpl implements BulkRawSaleRepository {
  final BulkRawSaleRemoteDataSource _remote;
  final ConnectionChecker _connection;
  final ApiErrorHandler _errors;
  final EnvConfig _config;

  const BulkRawSaleRepositoryImpl(
    this._remote,
    this._connection,
    this._errors,
    this._config,
  );

  @override
  Future<ApiResult<BulkRawSaleReceipt>> submit(
    BulkRawSaleDraft draft,
    String key,
  ) async {
    final blocked = await ensureNetwork<BulkRawSaleReceipt>(
      _config,
      _connection,
    );
    if (blocked != null) return blocked;
    try {
      return ApiSuccess(await _remote.submit(draft, key));
    } on Object catch (error) {
      return ApiFailure(_errors.handle(error));
    }
  }
}
