import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class LoadSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  LoadSalesInvoiceUseCase(this._repository);

  Future<ApiResult<SalesInvoice>> call(int id) {
    return _repository.fetchSalesInvoice(id);
  }
}
