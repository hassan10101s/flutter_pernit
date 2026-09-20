import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../models/sales_invoice_model.dart';

abstract class SalesInvoiceRemoteDataSource {
  Future<PagePayload> fetchSalesInvoices({
    required int page,
    String? search,
    String? status,
    String? syncStatus,
  });

  Future<SalesInvoiceModel> fetchSalesInvoice(int id);

  Future<SalesInvoiceModel> createSalesInvoice(
    SalesInvoiceModel model,
  );

  Future<SalesInvoiceModel> updateSalesInvoice(
    int id,
    SalesInvoiceModel model,
  );

  Future<void> deleteSalesInvoice(int id);
}

class DioSalesInvoiceRemoteDataSource implements SalesInvoiceRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioSalesInvoiceRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchSalesInvoices({
    required int page,
    String? search,
    String? status,
    String? syncStatus,
  }) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.salesInvoices,
      queryParameters: {
        'page': page,
        'ordering': '-created_at',
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
        if (status != null) 'status': status,
        if (syncStatus != null) 'sync_status': syncStatus,
      },
      cancelToken: _listToken,
    );
    final payload = response.data;
    final data = payload is Map<String, dynamic> ? payload : <String, dynamic>{};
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
  Future<SalesInvoiceModel> fetchSalesInvoice(int id) async {
    final response =
        await _dio.get<dynamic>('${ApiConstants.salesInvoices}$id/');
    return SalesInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<SalesInvoiceModel> createSalesInvoice(
    SalesInvoiceModel model,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesInvoices,
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return SalesInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<SalesInvoiceModel> updateSalesInvoice(
    int id,
    SalesInvoiceModel model,
  ) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.salesInvoices}$id/',
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return SalesInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<void> deleteSalesInvoice(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.salesInvoices}$id/');
  }
}
