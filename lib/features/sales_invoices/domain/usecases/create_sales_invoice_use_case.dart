import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class CreateSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  CreateSalesInvoiceUseCase(this._repository);

  Future<ApiResult<SalesInvoice>> call(SalesInvoiceDraft draft) {
    return _repository.createSalesInvoice(draft);
  }
}
