import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/usecases/load_sales_invoices_use_case.dart';
import 'sales_invoice_state.dart';

class SalesInvoiceCubit extends SafeCubit<SalesInvoiceState> {
  final LoadSalesInvoicesUseCase _load;
  int _requestId = 0;

  SalesInvoiceCubit(this._load) : super(const SalesInvoiceInitial());

  Future<void> load() async {
    final requestId = ++_requestId;
    safeEmit(
      SalesInvoiceLoading(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(page: 1);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<SalesInvoicePage>(:final data):
        safeEmit(
          SalesInvoiceLoaded(items: data.items, page: 1, hasMore: data.hasMore),
        );
      case ApiFailure<SalesInvoicePage>(:final failure):
        safeEmit(
          SalesInvoiceFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is SalesInvoiceLoadingMore) return;
    final nextPage = state.page + 1;
    safeEmit(
      SalesInvoiceLoadingMore(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(page: nextPage);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<SalesInvoicePage>(:final data):
        safeEmit(
          SalesInvoiceLoaded(
            items: [...state.items, ...data.items],
            page: nextPage,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure<SalesInvoicePage>(:final failure):
        safeEmit(
          SalesInvoiceFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }
}
