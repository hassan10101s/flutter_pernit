import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';

abstract class SalesInvoiceRepository {
  Future<ApiResult<SalesInvoicePage>> fetchSalesInvoices({
    int page = 1,
    String? search,
  });

  Future<ApiResult<SalesInvoice>> fetchSalesInvoice(int id);

  Future<ApiResult<SalesInvoice>> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  );

  Future<ApiResult<SalesInvoice>> postSalesInvoice(int id);
}
