import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_sales_order_by_id_use_case.dart';
import '../../domain/usecases/update_sales_order_status_use_case.dart';
import '../../domain/entities/sales_order.dart';
import '../bloc/order_action_state.dart';

class SalesStatusCubit extends SafeCubit<OrderActionState<SalesOrder>> {
  final LoadSalesOrderByIdUseCase _loadOrder;
  final UpdateSalesOrderStatusUseCase _updateStatus;

  SalesStatusCubit(this._loadOrder, this._updateStatus)
    : super(const OrderActionInitial());

  Future<void> load(int id) async {
    safeEmit(const OrderActionLoading());
    final result = await _loadOrder(id);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderActionReady(data));
      case ApiFailure(:final failure):
        safeEmit(OrderActionFailure(failure));
    }
  }

  Future<void> updateStatus(int id, String status) async {
    final current = state.item;
    if (current == null) {
      return;
    }
    safeEmit(OrderActionSubmitting(current));
    final result = await _updateStatus(id, status);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderActionSuccess(data));
      case ApiFailure(:final failure):
        safeEmit(OrderActionFailure(failure, item: current));
    }
  }
}
