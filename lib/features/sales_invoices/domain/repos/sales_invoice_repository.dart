import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';

abstract class SalesInvoiceRepository {
  Future<ApiResult<List<SalesInvoice>>> fetchSalesInvoices({
    int page = 1,
    String? search,
    SalesInvoiceStatus? status,
    SalesInvoiceSyncStatus? syncStatus,
  });

  Future<ApiResult<SalesInvoice>> fetchSalesInvoice(int id);

  Future<ApiResult<SalesInvoice>> createSalesInvoice(
    SalesInvoiceDraft draft,
  );

  Future<ApiResult<SalesInvoice>> updateSalesInvoice(
    int id,
    SalesInvoiceDraft draft,
  );

  Future<ApiResult<void>> deleteSalesInvoice(int id);
}
