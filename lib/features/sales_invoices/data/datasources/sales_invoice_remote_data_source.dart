import 'package:dio/dio.dart';

import '../../../../core/network/api_constants.dart';
import '../../../../core/pagination/page_payload.dart';
import '../../domain/entities/sales_invoice.dart';
import '../models/sales_invoice_model.dart';

abstract class SalesInvoiceRemoteDataSource {
  Future<PagePayload> fetchSalesInvoices({required int page, String? search});

  Future<SalesInvoiceModel> fetchSalesInvoice(int id);

  Future<SalesInvoiceModel> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  );

  Future<SalesInvoiceModel> postSalesInvoice(int id);
}

class DioSalesInvoiceRemoteDataSource implements SalesInvoiceRemoteDataSource {
  final Dio _dio;
  CancelToken? _listToken;

  DioSalesInvoiceRemoteDataSource(this._dio);

  @override
  Future<PagePayload> fetchSalesInvoices({
    required int page,
    String? search,
  }) async {
    _listToken?.cancel();
    _listToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.salesInvoices,
      queryParameters: {
        'page': page,
        'ordering': '-created_at',
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
      },
      cancelToken: _listToken,
    );
    final payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Expected paginated sales invoices object.');
    }
    final results = payload['results'];
    if (results is! List<dynamic>) {
      throw const FormatException('Expected sales invoice results list.');
    }
    final items = <Map<String, dynamic>>[];
    for (final item in results) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'Expected sales invoice object in results.',
        );
      }
      items.add(item);
    }
    final count = payload['count'];
    if (count is! int) {
      throw const FormatException('Expected sales invoice result count.');
    }
    final next = payload['next'];
    if (next != null && next is! String) {
      throw const FormatException('Expected sales invoice next-page URL.');
    }
    return PagePayload(
      items: items,
      totalCount: count,
      hasMore: next is String && next.isNotEmpty,
    );
  }

  @override
  Future<SalesInvoiceModel> fetchSalesInvoice(int id) async {
    final response = await _dio.get<dynamic>(ApiConstants.salesInvoice(id));
    return SalesInvoiceModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SalesInvoiceModel> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesInvoiceAction(id, 'price'),
      data: {
        'currency_code': pricing.currencyCode,
        if (pricing.currencyCode != 'EGP' && pricing.exchangeRate != null)
          'exchange_rate': pricing.exchangeRate,
        'discount_percentage': pricing.discountPercentage,
        'tax_percentage': pricing.taxPercentage,
        'line_prices': [
          for (final linePrice in pricing.linePrices)
            {'line_id': linePrice.lineId, 'unit_price': linePrice.unitPrice},
        ],
      },
    );
    return SalesInvoiceModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<SalesInvoiceModel> postSalesInvoice(int id) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.salesInvoiceAction(id, 'post'),
    );
    return SalesInvoiceModel.fromJson(response.data as Map<String, dynamic>);
  }
}
