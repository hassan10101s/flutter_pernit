import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_purchase_order_by_id_use_case.dart';
import '../../domain/usecases/create_purchase_order_use_case.dart';
import '../../domain/usecases/update_purchase_order_use_case.dart';
import '../../domain/usecases/search_suppliers_use_case.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/purchase_order_draft.dart';
import '../../domain/entities/order_lookup.dart';
import '../bloc/order_form_state.dart';

class PurchaseFormCubit extends SafeCubit<OrderFormState<PurchaseOrder>> {
  final LoadPurchaseOrderByIdUseCase _loadOrder;
  final CreatePurchaseOrderUseCase _createOrder;
  final UpdatePurchaseOrderUseCase _updateOrder;
  final SearchSuppliersUseCase _searchSuppliers;

  PurchaseFormCubit(
    this._loadOrder,
    this._createOrder,
    this._updateOrder,
    this._searchSuppliers,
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
    required PurchaseOrderDraft draft,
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

  Future<List<OrderLookup>> searchSuppliers(String query) async {
    final result = await _searchSuppliers(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
