import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class LoadSalesInvoicesUseCase {
  final SalesInvoiceRepository _repository;

  LoadSalesInvoicesUseCase(this._repository);

  Future<ApiResult<SalesInvoicePage>> call({int page = 1, String? search}) {
    return _repository.fetchSalesInvoices(page: page, search: search);
  }
}
