import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../domain/bulk_raw_sale.dart';

sealed class BulkRawSaleState {
  const BulkRawSaleState();
}

class BulkRawSaleEditing extends BulkRawSaleState {
  final Failure? failure;
  const BulkRawSaleEditing([this.failure]);
}

class BulkRawSaleSubmitting extends BulkRawSaleState {
  const BulkRawSaleSubmitting();
}

class BulkRawSalePending extends BulkRawSaleState {
  final Failure failure;
  const BulkRawSalePending(this.failure);
}

class BulkRawSaleCompleted extends BulkRawSaleState {
  final BulkRawSaleReceipt receipt;
  const BulkRawSaleCompleted(this.receipt);
}

class BulkRawSaleCubit extends SafeCubit<BulkRawSaleState> {
  final CompleteBulkRawSale _complete;
  final IdempotencyKeyFactory _keys;
  (BulkRawSaleDraft, String)? _pending;

  BulkRawSaleCubit(this._complete, this._keys)
    : super(const BulkRawSaleEditing());

  Future<void> submit(BulkRawSaleDraft draft) async {
    if (state is! BulkRawSaleEditing) return;
    _pending = (draft, _keys.startOperation().key);
    await _send();
  }

  Future<void> retry() async {
    if (state is BulkRawSalePending) await _send();
  }

  Future<void> _send() async {
    final (draft, key) = _pending!;
    final wasPending = state is BulkRawSalePending;
    safeEmit(const BulkRawSaleSubmitting());
    switch (await _complete(draft, key)) {
      case ApiSuccess(:final data):
        _pending = null;
        safeEmit(BulkRawSaleCompleted(data));
      case ApiFailure(:final failure):
        final uncertain =
            const {
              FailureCode.timeout,
              FailureCode.network,
              FailureCode.server,
              FailureCode.unknown,
            }.contains(failure.code) ||
            failure.serverCode == 'request.idempotency_in_progress' ||
            (wasPending && failure.code != FailureCode.validation);
        if (uncertain) {
          safeEmit(BulkRawSalePending(failure));
        } else {
          _pending = null;
          safeEmit(BulkRawSaleEditing(failure));
        }
    }
  }
}
