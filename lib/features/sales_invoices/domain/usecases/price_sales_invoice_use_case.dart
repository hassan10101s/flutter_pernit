import '../../../../core/errors/api_result.dart';
import '../entities/sales_invoice.dart';
import '../repos/sales_invoice_repository.dart';

class PriceSalesInvoiceUseCase {
  final SalesInvoiceRepository _repository;

  PriceSalesInvoiceUseCase(this._repository);

  Future<ApiResult<SalesInvoice>> call(int id, SalesInvoicePricing pricing) {
    return _repository.priceSalesInvoice(id, pricing);
  }
}
