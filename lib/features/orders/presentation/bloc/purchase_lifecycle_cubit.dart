import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_purchase_order_by_id_use_case.dart';
import '../../domain/usecases/close_purchase_order_use_case.dart';
import '../../domain/usecases/reopen_purchase_order_use_case.dart';
import '../../domain/entities/purchase_order.dart';
import '../bloc/order_action_state.dart';

class PurchaseLifecycleCubit
    extends SafeCubit<OrderActionState<PurchaseOrder>> {
  final LoadPurchaseOrderByIdUseCase _loadOrder;
  final ClosePurchaseOrderUseCase _closeOrder;
  final ReopenPurchaseOrderUseCase _reopenOrder;

  PurchaseLifecycleCubit(this._loadOrder, this._closeOrder, this._reopenOrder)
    : super(const OrderActionInitial());

  Future<void> load(int id) async {
    safeEmit(const OrderActionLoading());
    final result = await _loadOrder(id);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderActionReady(data));
      case ApiFailure(:final failure):
        safeEmit(OrderActionFailure(failure));
    }
  }

  Future<bool> closeOrder(int id, {String? reason}) {
    return _submit(id, close: true, reason: reason);
  }

  Future<bool> reopenOrder(int id, {String? reason}) {
    return _submit(id, close: false, reason: reason);
  }

  Future<bool> _submit(int id, {required bool close, String? reason}) async {
    final current = state.item;
    if (current == null) return false;
    safeEmit(OrderActionSubmitting(current));
    final result = close
        ? await _closeOrder(id, reason: reason)
        : await _reopenOrder(id, reason: reason);
    if (isClosed) return false;
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderActionSuccess(data));
        return true;
      case ApiFailure(:final failure):
        safeEmit(OrderActionFailure(failure, item: current));
        return false;
    }
  }
}
