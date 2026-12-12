import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../models/payment_model.dart';

abstract class PaymentRemoteDataSource {
  Future<PagePayload> fetchPayments({
    required int page,
    String? search,
    String? paymentType,
    String? paymentMethod,
    String? status,
    String? syncStatus,
  });

  Future<PaymentModel> fetchPayment(int id);

  Future<PaymentModel> createPayment(PaymentModel model);

  Future<PaymentModel> updatePayment(int id, PaymentModel model);

  Future<PaymentModel> postPayment(int id);

  Future<void> deletePayment(int id);
}

class DioPaymentRemoteDataSource implements PaymentRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioPaymentRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchPayments({
    required int page,
    String? search,
    String? paymentType,
    String? paymentMethod,
    String? status,
    String? syncStatus,
  }) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.payments,
      queryParameters: {
        'page': page,
        'ordering': '-created_at',
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
        'payment_type': ?paymentType,
        'payment_method': ?paymentMethod,
        'status': ?status,
        'sync_status': ?syncStatus,
      },
      cancelToken: _listToken,
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic>
        ? payload
        : <String, dynamic>{};
    final results = data['results'];
    final items = results is List<dynamic>
        ? results.whereType<Map<String, dynamic>>().toList(growable: false)
        : <Map<String, dynamic>>[];
    final count = (data['count'] as num?)?.toInt() ?? items.length;
    final next = data['next'];
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<PaymentModel> fetchPayment(int id) async {
    final response = await _dio.get<dynamic>('${ApiConstants.payments}$id/');
    return PaymentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PaymentModel> createPayment(PaymentModel model) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.payments,
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return PaymentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PaymentModel> updatePayment(int id, PaymentModel model) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.payments}$id/',
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return PaymentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<PaymentModel> postPayment(int id) async {
    final response = await _dio.post<dynamic>(
      '${ApiConstants.payments}$id/post/',
    );
    return PaymentModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> deletePayment(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.payments}$id/');
  }
}
