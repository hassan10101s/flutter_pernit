import '../../../../core/errors/api_result.dart';
import '../repos/sales_invoice_repository.dart';

class DeleteSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  DeleteSalesInvoiceUseCase(this._repository);

  Future<ApiResult<void>> call(int id) {
    return _repository.deleteSalesInvoice(id);
  }
}
