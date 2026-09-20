import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_sales_order_by_id_use_case.dart';
import '../../domain/usecases/create_sales_order_use_case.dart';
import '../../domain/usecases/update_sales_order_use_case.dart';
import '../../domain/usecases/search_customers_use_case.dart';
import '../../domain/usecases/search_warehouses_use_case.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_order_draft.dart';
import '../../domain/entities/order_lookup.dart';
import '../bloc/order_form_state.dart';

class SalesFormCubit extends SafeCubit<OrderFormState<SalesOrder>> {
  final LoadSalesOrderByIdUseCase _loadOrder;
  final CreateSalesOrderUseCase _createOrder;
  final UpdateSalesOrderUseCase _updateOrder;
  final SearchCustomersUseCase _searchCustomers;
  final SearchWarehousesUseCase _searchWarehouses;

  SalesFormCubit(
    this._loadOrder,
    this._createOrder,
    this._updateOrder,
    this._searchCustomers,
    this._searchWarehouses,
  ) : super(const OrderFormInitial());

  Future<void> load(int id) async {
    safeEmit(const OrderFormLoading());
    final result = await _loadOrder(id);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderFormReady(item: data));
      case ApiFailure(:final failure):
        safeEmit(OrderFormFailure(failure));
    }
  }

  Future<void> submit({
    required int? id,
    required SalesOrderDraft draft,
  }) async {
    safeEmit(OrderFormSubmitting(item: state.item));
    final result = id == null
        ? await _createOrder(draft)
        : await _updateOrder(id, draft);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(OrderFormSuccess(data));
      case ApiFailure(:final failure):
        safeEmit(OrderFormFailure(failure, item: state.item));
    }
  }

  Future<List<OrderLookup>> searchCustomers(String query) async {
    final result = await _searchCustomers(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<List<OrderLookup>> searchWarehouses(String query) async {
    final result = await _searchWarehouses(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
