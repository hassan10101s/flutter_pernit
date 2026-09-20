import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/pagination/page_payload.dart';
import '../models/purchase_invoice_model.dart';

abstract class PurchaseInvoiceRemoteDataSource {
  Future<PagePayload> fetchPurchaseInvoices({
    required int page,
    String? search,
    String? status,
    String? syncStatus,
  });

  Future<PurchaseInvoiceModel> fetchPurchaseInvoice(int id);

  Future<PurchaseInvoiceModel> createPurchaseInvoice(
    PurchaseInvoiceModel model,
  );

  Future<PurchaseInvoiceModel> updatePurchaseInvoice(
    int id,
    PurchaseInvoiceModel model,
  );

  Future<void> deletePurchaseInvoice(int id);
}

class DioPurchaseInvoiceRemoteDataSource
    implements PurchaseInvoiceRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioPurchaseInvoiceRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchPurchaseInvoices({
    required int page,
    String? search,
    String? status,
    String? syncStatus,
  }) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.purchaseInvoices,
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
  Future<PurchaseInvoiceModel> fetchPurchaseInvoice(int id) async {
    final response =
        await _dio.get<dynamic>('${ApiConstants.purchaseInvoices}$id/');
    return PurchaseInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PurchaseInvoiceModel> createPurchaseInvoice(
    PurchaseInvoiceModel model,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.purchaseInvoices,
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return PurchaseInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<PurchaseInvoiceModel> updatePurchaseInvoice(
    int id,
    PurchaseInvoiceModel model,
  ) async {
    final response = await _dio.put<dynamic>(
      '${ApiConstants.purchaseInvoices}$id/',
      data: model.toJson(),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return PurchaseInvoiceModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<void> deletePurchaseInvoice(int id) async {
    await _dio.delete<dynamic>('${ApiConstants.purchaseInvoices}$id/');
  }
}
