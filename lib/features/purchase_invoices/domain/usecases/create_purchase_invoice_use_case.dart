import '../../../../core/errors/api_result.dart';
import '../entities/purchase_invoice.dart';
import '../repos/purchase_invoice_repository.dart';

class CreatePurchaseInvoiceUseCase {
  final PurchaseInvoiceRepository _repository;

  CreatePurchaseInvoiceUseCase(this._repository);

  Future<ApiResult<PurchaseInvoice>> call(PurchaseInvoiceDraft draft) {
    return _repository.createPurchaseInvoice(draft);
  }
}
