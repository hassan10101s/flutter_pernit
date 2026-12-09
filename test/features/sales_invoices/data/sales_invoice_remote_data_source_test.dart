import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/network/api_constants.dart';
import 'package:flutter_pernit/features/sales_invoices/data/datasources/sales_invoice_remote_data_source.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/entities/sales_invoice.dart';

void main() {
  late Dio dio;
  late DioSalesInvoiceRemoteDataSource dataSource;
  late _MockAdapter adapter;

  setUp(() {
    adapter = _MockAdapter();
    dio = Dio()..httpClientAdapter = adapter;
    dataSource = DioSalesInvoiceRemoteDataSource(dio);
  });

  test('loads an invoice detail from its read endpoint', () async {
    adapter.responseData = _invoiceJson();

    final invoice = await dataSource.fetchSalesInvoice(93);

    expect(adapter.lastRequestOptions?.method, 'GET');
    expect(adapter.lastRequestOptions?.path, ApiConstants.salesInvoice(93));
    expect(invoice.id, 93);
  });

  test(
    'reads list pagination metadata instead of inferring page size',
    () async {
      adapter.responseData = {
        'count': 21,
        'next': 'https://api.example.test/v1/erp/sales-invoices/?page=2',
        'previous': null,
        'results': [_invoiceJson()],
      };

      final page = await dataSource.fetchSalesInvoices(page: 1);

      expect(page.totalCount, 21);
      expect(page.hasMore, isTrue);
      expect(page.items, hasLength(1));
    },
  );

  test(
    'rejects malformed paginated responses instead of returning empty data',
    () {
      adapter.responseData = {'count': 0, 'results': null, 'next': null};

      expect(
        () => dataSource.fetchSalesInvoices(page: 1),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test('prices invoice with exactly the supplied line entries', () async {
    adapter.responseData = _invoiceJson();
    const pricing = SalesInvoicePricing(
      currencyCode: 'USD',
      exchangeRate: '50',
      discountPercentage: '0',
      taxPercentage: '0',
      linePrices: [SalesInvoiceLinePrice(lineId: 101, unitPrice: '240')],
    );

    await dataSource.priceSalesInvoice(93, pricing);

    expect(adapter.lastRequestOptions?.method, 'POST');
    expect(
      adapter.lastRequestOptions?.path,
      ApiConstants.salesInvoiceAction(93, 'price'),
    );
    final body = jsonDecode(adapter.lastBody!) as Map<String, dynamic>;
    expect(body, {
      'currency_code': 'USD',
      'exchange_rate': '50',
      'discount_percentage': '0',
      'tax_percentage': '0',
      'line_prices': [
        {'line_id': 101, 'unit_price': '240'},
      ],
    });
  });

  test('omits exchange rate for EGP pricing', () async {
    adapter.responseData = _invoiceJson();
    const pricing = SalesInvoicePricing(
      currencyCode: 'EGP',
      discountPercentage: '0',
      taxPercentage: '14',
      linePrices: [SalesInvoiceLinePrice(lineId: 101, unitPrice: '12000')],
    );

    await dataSource.priceSalesInvoice(93, pricing);

    final body = jsonDecode(adapter.lastBody!) as Map<String, dynamic>;
    expect(body, isNot(contains('exchange_rate')));
    expect(body['line_prices'], hasLength(1));
  });

  test('posts an invoice with no request body', () async {
    adapter.responseData = _invoiceJson();

    await dataSource.postSalesInvoice(93);

    expect(adapter.lastRequestOptions?.method, 'POST');
    expect(
      adapter.lastRequestOptions?.path,
      ApiConstants.salesInvoiceAction(93, 'post'),
    );
    expect(adapter.lastBody, anyOf(isNull, isEmpty));
  });
}

Map<String, dynamic> _invoiceJson() => {
  'id': 93,
  'invoice_no': 'INV-93',
  'source_type': 'finished_goods_loading',
  'source_loading': 58,
  'raw_material_sale': null,
  'customer': 12,
  'customer_name': 'Delta Customer',
  'invoice_date': '2026-12-09',
  'currency_code': 'EGP',
  'exchange_rate': '1.000000',
  'total_amount': '30000.000000',
  'discount_percentage': '0',
  'discount_amount': '0',
  'tax_percentage': '0',
  'tax_amount': '0',
  'net_amount': '30000.000000',
  'base_total_amount': '30000.000000',
  'base_discount_amount': '0',
  'base_tax_amount': '0',
  'base_net_amount': '30000.000000',
  'status': 'draft',
  'lines': [],
};

class _MockAdapter implements HttpClientAdapter {
  dynamic responseData;
  RequestOptions? lastRequestOptions;
  String? lastBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    lastRequestOptions = options;
    if (requestStream != null) {
      final bytes = <int>[];
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
      if (bytes.isNotEmpty) lastBody = utf8.decode(bytes);
    }

    return ResponseBody.fromBytes(
      utf8.encoder.convert(jsonEncode(responseData)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
