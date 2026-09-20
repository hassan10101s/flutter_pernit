import '../../../../core/errors/api_result.dart';
import '../entities/purchase_invoice.dart';
import '../repos/purchase_invoice_repository.dart';

class LoadPurchaseInvoicesUseCase {
  final PurchaseInvoiceRepository _repository;

  LoadPurchaseInvoicesUseCase(this._repository);

  Future<ApiResult<List<PurchaseInvoice>>> call({
    int page = 1,
    String? search,
    InvoiceStatus? status,
    InvoiceSyncStatus? syncStatus,
  }) {
    return _repository.fetchPurchaseInvoices(
      page: page,
      search: search,
      status: status,
      syncStatus: syncStatus,
    );
  }
}
