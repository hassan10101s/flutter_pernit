import 'dart:typed_data';
import 'package:dio/dio.dart';

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';

class FinishedGoodsLoadingRemoteDataSource {
  final Dio _dio;
  const FinishedGoodsLoadingRemoteDataSource(this._dio);

  static const _receipts = '${ApiConstants.erpBasePath}loading-receipts/';

  Future<List<Map<String, dynamic>>> pages(
    String path,
    Map<String, dynamic> query,
    String field,
    int id,
  ) async {
    final result = <Map<String, dynamic>>[];
    for (int page = 1; ; page++) {
      final data = (await _dio.get<dynamic>(
        path,
        queryParameters: {...query, field: id, 'page': page},
      )).data;
      result.addAll(
        listFromPayload(data).where((r) => readInt(r[field]) == id),
      );
      if (data is! Map || data['next'] == null) return result;
    }
  }

  Future<Map<String, dynamic>> fetchRecord(String path) async =>
      mapFromResponse((await _dio.get<dynamic>(path)).data);

  Future<T> _post<T>(
    String path,
    Object data,
    String key, {
    T Function(dynamic)? parse,
  }) async {
    final response = await _dio.post<dynamic>(
      path,
      data: data,
      options: Options(
        extra: {
          IdempotencyInterceptor.requiredExtraKey: true,
          IdempotencyInterceptor.valueExtraKey: key,
        },
      ),
    );
    return parse != null
        ? parse(response.data)
        : mapFromResponse(response.data) as T;
  }

  Future<Map<String, dynamic>> arrive(
    int line,
    String driver,
    String vehicle,
    String key,
  ) => _post('${ApiConstants.warehouseOps}$line/arrive/', {
    'driver_name': driver,
    'vehicle_no': vehicle,
  }, key);

  Future<List<Map<String, dynamic>>> reserve(
    int receipt,
    int package,
    String tons,
    String key,
  ) => _post(
    '$_receipts$receipt/reserve-batches/',
    {'package_spec': package, 'quantity_tons': tons},
    key,
    parse: (data) => (data as List).map((row) => mapFromResponse(row)).toList(),
  );

  Future<Map<String, dynamic>> weigh(
    int receipt,
    String kg,
    (String, Uint8List) photo,
    String key,
  ) => _post(
    '$_receipts$receipt/record-scale-weight/',
    FormData.fromMap({
      'actual_scale_weight_kg': kg,
      'weighbridge_image': MultipartFile.fromBytes(
        photo.$2,
        filename: photo.$1,
      ),
    }),
    key,
  );

  Future<Map<String, dynamic>> dispatch(
    int receipt,
    String reference,
    String key,
  ) => _post('$_receipts$receipt/complete-loading/', {
    'confirm': true,
    'delivery_reference': reference,
  }, key);
}
