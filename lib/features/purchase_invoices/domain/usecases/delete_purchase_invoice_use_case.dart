import '../../../../core/errors/api_result.dart';
import '../repos/purchase_invoice_repository.dart';

class DeletePurchaseInvoiceUseCase {
  final PurchaseInvoiceRepository _repository;

  DeletePurchaseInvoiceUseCase(this._repository);

  Future<ApiResult<void>> call(int id) {
    return _repository.deletePurchaseInvoice(id);
  }
}
