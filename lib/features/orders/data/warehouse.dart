import 'package:dio/dio.dart';
import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/helpers/json_helpers.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../../../core/network/network_guard.dart';
import '../domain/warehouse.dart';
import 'models/sales_order_detail_model.dart';

class WarehouseRemoteDataSource {
  final Dio dio;
  const WarehouseRemoteDataSource(this.dio);
  WarehouseTask task(Map<String, dynamic> row) {
    String field(String name) => readString(row[name]) ?? '';
    final id = readInt(row['id']);
    if (id == null || field('number').isEmpty) throw const FormatException();
    return (
      id: id,
      number: field('number'),
      name: field('name'),
      source: field('source'),
      customer: field('customer'),
      status: field('status'),
      vehicle: field('vehicle_no'),
      driver: field('driver_name'),
      quantity:
          readString(
            row['accepted_bags'] ?? row['remaining'] ?? row['quantity'],
          ) ??
          '',
      actual: readString(row['received_bags'] ?? row['actual']) ?? '',
      receipt: field('receipt_no'),
      blocked: row['blocked'] == true,
      invoiceId: readInt(row['invoice_id']),
      package: field('package'),
      line: row['sales_order'] == null ? null : salesDetailFromJson(row),
    );
  }

  Future<WarehousePage> fetch(WarehouseList list, int page) async {
    final path = list == WarehouseList.history ? 'intake' : list.name;
    final data = (await dio.get<dynamic>(
      '${ApiConstants.warehouseOps}$path/',
      queryParameters: {
        'page': page,
        if (list == WarehouseList.history) 'history': 1,
      },
    )).data;
    return (
      rows: listFromPayload(data).map(task).toList(),
      more: data is Map && data['next'] != null,
    );
  }

  Future<WarehouseTask> submit(WarehouseCommand cmd, String key) async {
    final path = switch (cmd.action) {
      WarehouseAction.receive => 'receive',
      WarehouseAction.rawArrive => 'raw-arrive',
      WarehouseAction.rawLoad => 'raw-load',
      WarehouseAction.rawWeigh => 'raw-weigh',
      WarehouseAction.rawExit => 'raw-exit',
    };
    final photo = cmd.photo;
    final result = await dio.post<dynamic>(
      '${ApiConstants.warehouseOps}${cmd.id}/$path/',
      data: photo == null
          ? cmd.fields
          : FormData.fromMap({
              ...cmd.fields,
              'weighbridge_image': MultipartFile.fromBytes(
                photo.$2,
                filename: photo.$1,
              ),
            }),
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
    return task(mapFromResponse(result.data));
  }
}

class WarehouseRepositoryImpl implements WarehouseRepository {
  final WarehouseRemoteDataSource remote;
  final EnvConfig config;
  final ConnectionChecker connection;
  final ApiErrorHandler errors;
  const WarehouseRepositoryImpl(
    this.remote,
    this.config,
    this.connection,
    this.errors,
  );
  Future<ApiResult<T>> _run<T>(Future<T> Function() fn) async {
    try {
      final blocked = await ensureNetwork<T>(config, connection);
      if (blocked != null) return blocked;
      return ApiSuccess(await fn());
    } on Object catch (e) {
      return ApiFailure(errors.handle(e));
    }
  }

  @override
  Future<ApiResult<WarehousePage>> fetch(WarehouseList list, int page) =>
      _run(() => remote.fetch(list, page));
  @override
  Future<ApiResult<WarehouseTask>> submit(WarehouseCommand cmd, String key) =>
      _run(() => remote.submit(cmd, key));
}
