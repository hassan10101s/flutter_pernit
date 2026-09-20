import '../../../../core/errors/api_result.dart';
import '../entities/purchase_invoice.dart';

abstract class PurchaseInvoiceRepository {
  Future<ApiResult<List<PurchaseInvoice>>> fetchPurchaseInvoices({
    int page = 1,
    String? search,
    InvoiceStatus? status,
    InvoiceSyncStatus? syncStatus,
  });

  Future<ApiResult<PurchaseInvoice>> fetchPurchaseInvoice(int id);

  Future<ApiResult<PurchaseInvoice>> createPurchaseInvoice(
    PurchaseInvoiceDraft draft,
  );

  Future<ApiResult<PurchaseInvoice>> updatePurchaseInvoice(
    int id,
    PurchaseInvoiceDraft draft,
  );

  Future<ApiResult<void>> deletePurchaseInvoice(int id);
}
