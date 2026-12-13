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
      'weighbridge_image': MultipartFile.fromBytes(
        draft.image,
        filename: draft.imageName,
      ),
    });
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.rawMaterialSales,
      data: form,
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
    final number = readString(response.data?['sale_no']);
    final invoiceId = readInt(response.data?['invoice_id']);
    if (number == null ||
        number.isEmpty ||
        invoiceId == null ||
        invoiceId <= 0) {
      throw const FormatException(
        'Bulk raw-material sale receipt is incomplete',
      );
    }
    return BulkRawSaleReceipt(number: number, invoiceId: invoiceId);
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
