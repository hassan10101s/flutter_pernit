import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/usecases/load_sales_invoices_use_case.dart';
import '../../domain/usecases/create_sales_invoice_use_case.dart';
import '../../domain/usecases/update_sales_invoice_use_case.dart';
import '../../domain/usecases/delete_sales_invoice_use_case.dart';
import 'sales_invoice_state.dart';

class SalesInvoiceCubit extends SafeCubit<SalesInvoiceState> {
  final LoadSalesInvoicesUseCase _load;
  final CreateSalesInvoiceUseCase _create;
  final UpdateSalesInvoiceUseCase _update;
  final DeleteSalesInvoiceUseCase _delete;
  int _requestId = 0;

  SalesInvoiceCubit(
    this._load,
    this._create,
    this._update,
    this._delete,
  ) : super(const SalesInvoiceInitial());

  Future<void> load() async {
    final requestId = ++_requestId;
    safeEmit(SalesInvoiceLoading(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: 1);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<List<SalesInvoice>>(:final data):
        safeEmit(SalesInvoiceLoaded(items: data, page: 1, hasMore: data.length >= 20));
      case ApiFailure<List<SalesInvoice>>(:final failure):
        safeEmit(SalesInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is SalesInvoiceLoadingMore) return;
    final nextPage = state.page + 1;
    safeEmit(SalesInvoiceLoadingMore(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: nextPage);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<List<SalesInvoice>>(:final data):
        safeEmit(SalesInvoiceLoaded(
          items: [...state.items, ...data],
          page: nextPage,
          hasMore: data.length >= 20,
        ));
      case ApiFailure<List<SalesInvoice>>(:final failure):
        safeEmit(SalesInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<bool> update(int id, SalesInvoiceDraft draft) async {
    final result = await _update(id, draft);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(SalesInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
        return false;
    }
  }

  Future<bool> create(SalesInvoiceDraft draft) async {
    final result = await _create(draft);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(SalesInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
        return false;
    }
  }

  Future<bool> delete(int id) async {
    final result = await _delete(id);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(SalesInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
        return false;
    }
  }
}
