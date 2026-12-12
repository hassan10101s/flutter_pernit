import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/payment.dart';
import '../../domain/usecases/load_payments_use_case.dart';
import '../../domain/usecases/create_payment_use_case.dart';
import '../../domain/usecases/delete_payment_use_case.dart';
import '../../domain/usecases/post_payment_use_case.dart';
import 'payment_state.dart';

class PaymentCubit extends SafeCubit<PaymentState> {
  final LoadPaymentsUseCase _loadPayments;
  final CreatePaymentUseCase _createPayment;
  final DeletePaymentUseCase _deletePayment;
  final PostPaymentUseCase _postPayment;
  int _requestId = 0;

  PaymentCubit(
    this._loadPayments,
    this._createPayment,
    this._deletePayment,
    this._postPayment,
  ) : super(const PaymentInitial());

  Future<void> load() async {
    final requestId = ++_requestId;
    safeEmit(
      PaymentLoading(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadPayments(page: 1);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<List<Payment>>(:final data):
        safeEmit(
          PaymentLoaded(items: data, page: 1, hasMore: data.length >= 20),
        );
      case ApiFailure<List<Payment>>(:final failure):
        safeEmit(
          PaymentFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is PaymentLoadingMore) return;
    final nextPage = state.page + 1;
    safeEmit(
      PaymentLoadingMore(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadPayments(page: nextPage);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<List<Payment>>(:final data):
        safeEmit(
          PaymentLoaded(
            items: [...state.items, ...data],
            page: nextPage,
            hasMore: data.length >= 20,
          ),
        );
      case ApiFailure<List<Payment>>(:final failure):
        safeEmit(
          PaymentFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<bool> delete(int id) async {
    final result = await _deletePayment(id);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          PaymentFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }

  Future<ApiResult<Payment>> create(PaymentDraft draft) =>
      _createPayment(draft);

  Future<ApiResult<Payment>> post(int id) => _postPayment(id);
}
