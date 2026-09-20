import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class UpdateSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  UpdateSalesInvoiceUseCase(this._repository);

  Future<ApiResult<SalesInvoice>> call(int id, SalesInvoiceDraft draft) {
    return _repository.updateSalesInvoice(id, draft);
  }
}
