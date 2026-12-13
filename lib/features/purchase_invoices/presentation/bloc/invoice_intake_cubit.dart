import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/invoice_intake.dart';

typedef InvoiceIntakeState = ({
  List<PendingPurchaseReceipt> rows,
  bool loading,
  bool hasMore,
  bool saving,
  Failure? failure,
});

class InvoiceIntakeCubit extends SafeCubit<InvoiceIntakeState> {
  final InvoiceIntake _useCase;
  final IdempotencyKeyFactory _keys;
  int _page = 0;
  final _operations = <Object, String>{};

  InvoiceIntakeCubit(this._useCase, this._keys)
    : super((
        rows: const [],
        loading: false,
        hasMore: false,
        saving: false,
        failure: null,
      ));

  Future<void> load({bool more = false}) async {
    if (state.loading || (more && !state.hasMore)) return;
    final page = more ? _page + 1 : 1;
    safeEmit((
      rows: state.rows,
      loading: true,
      hasMore: state.hasMore,
      saving: state.saving,
      failure: null,
    ));
    switch (await _useCase.pending(page)) {
      case ApiSuccess(:final data):
        _page = page;
        safeEmit((
          rows: more ? [...state.rows, ...data.rows] : data.rows,
          loading: false,
          hasMore: data.hasMore,
          saving: state.saving,
          failure: null,
        ));
      case ApiFailure(:final failure):
        safeEmit((
          rows: state.rows,
          loading: false,
          hasMore: state.hasMore,
          saving: state.saving,
          failure: failure,
        ));
    }
  }

  Future<int?> addExternal(ExternalInvoiceDraft draft) => _submit((
    draft.kind,
    draft.partyId,
    draft.reference,
    draft.description,
    draft.date,
    draft.subtotal,
    draft.tax,
  ), (key) => _useCase.addExternal(draft, key));

  Future<int?> confirmReceipt(ReceiptInvoiceConfirmation draft) => _submit((
    draft.receiptId,
    draft.reference,
    draft.unitPrice,
    draft.taxPercentage,
    draft.date,
  ), (key) => _useCase.confirmReceipt(draft, key));

  Future<int?> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  ) => _submit((
    invoiceId,
    account,
  ), (_) => _useCase.postExternalPurchase(invoiceId, account));

  Future<int?> _submit(
    Object payload,
    Future<ApiResult<int>> Function(String) request,
  ) async {
    if (state.saving) return null;
    safeEmit((
      rows: state.rows,
      loading: state.loading,
      hasMore: state.hasMore,
      saving: true,
      failure: null,
    ));
    final key = _operations.putIfAbsent(
      payload,
      () => _keys.startOperation().key,
    );
    switch (await request(key)) {
      case ApiSuccess(:final data):
        _operations.remove(payload);
        safeEmit((
          rows: state.rows,
          loading: state.loading,
          hasMore: state.hasMore,
          saving: false,
          failure: null,
        ));
        return data;
      case ApiFailure(:final failure):
        safeEmit((
          rows: state.rows,
          loading: state.loading,
          hasMore: state.hasMore,
          saving: false,
          failure: failure,
        ));
        return null;
    }
  }
}
