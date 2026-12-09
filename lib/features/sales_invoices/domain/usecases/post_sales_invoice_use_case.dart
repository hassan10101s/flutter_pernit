import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class PostSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  PostSalesInvoiceUseCase(this._repository);

  Future<ApiResult<SalesInvoice>> call(int id) {
    return _repository.postSalesInvoice(id);
  }
}
