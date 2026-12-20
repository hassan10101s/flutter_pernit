import 'package:dio/dio.dart';

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';

class FinishedGoodsLoadingRemoteDataSource {
  final Dio _dio;
  const FinishedGoodsLoadingRemoteDataSource(this._dio);

  static const _receipts = '${ApiConstants.erpBasePath}loading-receipts/';

  Future<T> _post<T>(
    String path,
    Map<String, dynamic> data,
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

  Future<Map<String, dynamic>> confirm(int order, String key) =>
      _post('${ApiConstants.salesOrders}$order/confirm/', {}, key);

  Future<Map<String, dynamic>> create({
    required int order,
    required int detail,
    required int product,
    required int warehouse,
    required String receiptNo,
    required String driver,
    required String vehicle,
    required String key,
  }) => _post(_receipts, {
    'sales_order': order,
    'sales_order_detail': detail,
    'product': product,
    'warehouse': warehouse,
    'receipt_no': receiptNo,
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

  Future<Map<String, dynamic>> weigh(int receipt, String kg, String key) =>
      _post('$_receipts$receipt/record-scale-weight/', {
        'actual_scale_weight_kg': kg,
      }, key);

  Future<Map<String, dynamic>> dispatch(
    int receipt,
    String reference,
    String key,
  ) => _post('$_receipts$receipt/complete-loading/', {
    'confirm': true,
    'delivery_reference': reference,
  }, key);
}
