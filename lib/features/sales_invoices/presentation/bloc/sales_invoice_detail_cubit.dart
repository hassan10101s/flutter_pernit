import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/usecases/load_sales_invoice_use_case.dart';
import '../../domain/usecases/price_sales_invoice_use_case.dart';
import '../../domain/usecases/post_sales_invoice_use_case.dart';
import 'sales_invoice_detail_state.dart';

class SalesInvoiceDetailCubit extends SafeCubit<SalesInvoiceDetailState> {
  final LoadSalesInvoiceUseCase _load;
  final PriceSalesInvoiceUseCase _price;
  final PostSalesInvoiceUseCase _post;
  var _loadRequestId = 0;

  SalesInvoiceDetailCubit(this._load, this._price, this._post)
    : super(const SalesInvoiceDetailInitial());

  Future<void> load(int invoiceId) async {
    if (state.isWorking) return;
    final requestId = ++_loadRequestId;
    final currentInvoice = state.invoice?.id == invoiceId
        ? state.invoice
        : null;
    safeEmit(SalesInvoiceDetailLoading(invoice: currentInvoice));
    final result = await _load(invoiceId);
    if (requestId != _loadRequestId || isClosed) return;
    switch (result) {
      case ApiSuccess<SalesInvoice>(:final data):
        safeEmit(SalesInvoiceDetailLoaded(data));
      case ApiFailure<SalesInvoice>(:final failure):
        safeEmit(SalesInvoiceDetailFailure(failure, invoice: currentInvoice));
    }
  }

  Future<bool> price(int invoiceId, SalesInvoicePricing pricing) async {
    if (state.isWorking ||
        state.invoice?.id != invoiceId ||
        state.invoice?.status != 'draft') {
      return false;
    }
    final invoice = state.invoice!;
    final invoiceLineIds = invoice.lines.map((line) => line.id).toSet();
    if (pricing.linePrices.length != invoiceLineIds.length ||
        pricing.linePrices.any(
          (linePrice) => !invoiceLineIds.contains(linePrice.lineId),
        ) ||
        pricing.linePrices
                .map((linePrice) => linePrice.lineId)
                .toSet()
                .length !=
            invoiceLineIds.length) {
      return false;
    }
    safeEmit(
      SalesInvoiceDetailWorking(
        invoice: invoice,
        action: SalesInvoiceDetailAction.pricing,
      ),
    );
    final result = await _price(invoiceId, pricing);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess<SalesInvoice>(:final data):
        safeEmit(SalesInvoiceDetailLoaded(data));
        return true;
      case ApiFailure<SalesInvoice>(:final failure):
        safeEmit(SalesInvoiceDetailFailure(failure, invoice: invoice));
        return false;
    }
  }

  Future<bool> post(int invoiceId) async {
    if (state.isWorking || state.invoice == null) return false;
    final invoice = state.invoice!;
    if (invoice.id != invoiceId ||
        invoice.status != 'draft' ||
        invoice.lines.isEmpty ||
        invoice.lines.any((line) => line.unitPrice == null)) {
      return false;
    }
    safeEmit(
      SalesInvoiceDetailWorking(
        invoice: invoice,
        action: SalesInvoiceDetailAction.posting,
      ),
    );
    final result = await _post(invoiceId);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess<SalesInvoice>(:final data):
        safeEmit(SalesInvoiceDetailLoaded(data));
        return true;
      case ApiFailure<SalesInvoice>(:final failure):
        safeEmit(SalesInvoiceDetailFailure(failure, invoice: invoice));
        return false;
    }
  }
}
