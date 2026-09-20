import '../../../../core/errors/api_result.dart';
import '../entities/purchase_invoice.dart';
import '../repos/purchase_invoice_repository.dart';

class UpdatePurchaseInvoiceUseCase {
  final PurchaseInvoiceRepository _repository;

  UpdatePurchaseInvoiceUseCase(this._repository);

  Future<ApiResult<PurchaseInvoice>> call(int id, PurchaseInvoiceDraft draft) {
    return _repository.updatePurchaseInvoice(id, draft);
  }
}
