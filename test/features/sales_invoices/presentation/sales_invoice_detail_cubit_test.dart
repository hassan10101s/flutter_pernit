import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/entities/sales_invoice.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/repos/sales_invoice_repository.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/load_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/price_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/usecases/post_sales_invoice_use_case.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/bloc/sales_invoice_detail_cubit.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/bloc/sales_invoice_detail_state.dart';

void main() {
  late _FakeSalesInvoiceRepository repository;
  late SalesInvoiceDetailCubit cubit;

  setUp(() {
    repository = _FakeSalesInvoiceRepository();
    cubit = SalesInvoiceDetailCubit(
      LoadSalesInvoiceUseCase(repository),
      PriceSalesInvoiceUseCase(repository),
      PostSalesInvoiceUseCase(repository),
    );
  });

  tearDown(() async => cubit.close());

  test('does not post until every invoice line has a price', () async {
    repository.invoice = _invoice(unitPrice: null);
    await cubit.load(93);

    final success = await cubit.post(93);
    final incompletePrice = await cubit.price(
      93,
      const SalesInvoicePricing(
        currencyCode: 'EGP',
        discountPercentage: '0',
        taxPercentage: '0',
        linePrices: [],
      ),
    );

    expect(success, isFalse);
    expect(repository.postCalls, 0);
    expect(incompletePrice, isFalse);
    expect(repository.priceCalls, 0);
    expect(cubit.state, isA<SalesInvoiceDetailLoaded>());
  });

  test('updates displayed invoice only after price request succeeds', () async {
    repository.invoice = _invoice(unitPrice: null);
    await cubit.load(93);
    repository.priceResult = ApiSuccess(_invoice(unitPrice: '240'));

    final success = await cubit.price(
      93,
      const SalesInvoicePricing(
        currencyCode: 'USD',
        exchangeRate: '50',
        discountPercentage: '0',
        taxPercentage: '0',
        linePrices: [SalesInvoiceLinePrice(lineId: 101, unitPrice: '240')],
      ),
    );

    expect(success, isTrue);
    expect(repository.lastPricing?.linePrices.single.lineId, 101);
    expect(cubit.state, isA<SalesInvoiceDetailLoaded>());
    expect(cubit.state.invoice?.lines.single.unitPrice, '240');
  });

  test('keeps invoice visible when pricing fails', () async {
    repository.invoice = _invoice(unitPrice: null);
    await cubit.load(93);
    repository.priceResult = const ApiFailure(
      Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
    );

    final success = await cubit.price(
      93,
      const SalesInvoicePricing(
        currencyCode: 'EGP',
        discountPercentage: '0',
        taxPercentage: '0',
        linePrices: [SalesInvoiceLinePrice(lineId: 101, unitPrice: '12000')],
      ),
    );

    expect(success, isFalse);
    expect(cubit.state, isA<SalesInvoiceDetailFailure>());
    expect(cubit.state.invoice?.id, 93);
    expect(cubit.state.failure?.messageKey, 'failureValidation');
  });
}

SalesInvoice _invoice({required String? unitPrice, String status = 'draft'}) {
  return SalesInvoice(
    id: 93,
    invoiceNo: 'INV-93',
    customer: 12,
    customerName: 'Customer',
    currencyCode: 'EGP',
    totalAmount: '0',
    discountPercentage: '0',
    discountAmount: '0',
    taxPercentage: '0',
    taxAmount: '0',
    netAmount: '0',
    baseTotalAmount: '0',
    baseDiscountAmount: '0',
    baseTaxAmount: '0',
    baseNetAmount: '0',
    status: status,
    lines: [
      SalesInvoiceLine(
        id: 101,
        lineNumber: 1,
        itemType: 'product',
        description: 'Product',
        quantityTons: '2.5',
        unitPrice: unitPrice,
        totalAmount: '0',
        discountAmount: '0',
        taxAmount: '0',
        netAmount: '0',
      ),
    ],
  );
}

class _FakeSalesInvoiceRepository implements SalesInvoiceRepository {
  SalesInvoice invoice = _invoice(unitPrice: null);
  ApiResult<SalesInvoice> priceResult = ApiSuccess(_invoice(unitPrice: '240'));
  ApiResult<SalesInvoice> postResult = ApiSuccess(
    _invoice(unitPrice: '240', status: 'posted'),
  );
  SalesInvoicePricing? lastPricing;
  var priceCalls = 0;
  var postCalls = 0;

  @override
  Future<ApiResult<SalesInvoicePage>> fetchSalesInvoices({
    int page = 1,
    String? search,
  }) async {
    return ApiSuccess(
      SalesInvoicePage(items: [invoice], totalCount: 1, hasMore: false),
    );
  }

  @override
  Future<ApiResult<SalesInvoice>> fetchSalesInvoice(int id) async {
    return ApiSuccess(invoice);
  }

  @override
  Future<ApiResult<SalesInvoice>> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  ) async {
    priceCalls++;
    lastPricing = pricing;
    return priceResult;
  }

  @override
  Future<ApiResult<SalesInvoice>> postSalesInvoice(int id) async {
    postCalls++;
    return postResult;
  }
}
