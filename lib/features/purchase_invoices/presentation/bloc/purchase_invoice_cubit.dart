import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../../domain/usecases/load_purchase_invoices_use_case.dart';
import '../../domain/usecases/create_purchase_invoice_use_case.dart';
import '../../domain/usecases/update_purchase_invoice_use_case.dart';
import '../../domain/usecases/delete_purchase_invoice_use_case.dart';
import 'purchase_invoice_state.dart';

class PurchaseInvoiceCubit extends SafeCubit<PurchaseInvoiceState> {
  final LoadPurchaseInvoicesUseCase _load;
  final CreatePurchaseInvoiceUseCase _create;
  final UpdatePurchaseInvoiceUseCase _update;
  final DeletePurchaseInvoiceUseCase _delete;
  int _requestId = 0;

  PurchaseInvoiceCubit(
    this._load,
    this._create,
    this._update,
    this._delete,
  ) : super(const PurchaseInvoiceInitial());

  Future<void> load() async {
    final requestId = ++_requestId;
    safeEmit(PurchaseInvoiceLoading(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: 1);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<List<PurchaseInvoice>>(:final data):
        safeEmit(PurchaseInvoiceLoaded(items: data, page: 1, hasMore: data.length >= 20));
      case ApiFailure<List<PurchaseInvoice>>(:final failure):
        safeEmit(PurchaseInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is PurchaseInvoiceLoadingMore) return;
    final nextPage = state.page + 1;
    safeEmit(PurchaseInvoiceLoadingMore(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: nextPage);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<List<PurchaseInvoice>>(:final data):
        safeEmit(PurchaseInvoiceLoaded(
          items: [...state.items, ...data],
          page: nextPage,
          hasMore: data.length >= 20,
        ));
      case ApiFailure<List<PurchaseInvoice>>(:final failure):
        safeEmit(PurchaseInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<bool> update(int id, PurchaseInvoiceDraft draft) async {
    final result = await _update(id, draft);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(PurchaseInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
        return false;
    }
  }

  Future<bool> create(PurchaseInvoiceDraft draft) async {
    final result = await _create(draft);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(PurchaseInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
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
        safeEmit(PurchaseInvoiceFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
        return false;
    }
  }
}
