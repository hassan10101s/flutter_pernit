import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_purchase_order_details_use_case.dart';
import '../../domain/usecases/create_purchase_order_detail_use_case.dart';
import '../../domain/usecases/update_purchase_order_detail_use_case.dart';
import '../../domain/usecases/delete_purchase_order_detail_use_case.dart';
import '../../domain/usecases/search_raw_materials_use_case.dart';
import '../../domain/usecases/search_units_use_case.dart';
import '../../domain/entities/purchase_order_detail.dart';
import '../../domain/entities/purchase_order_detail_draft.dart';
import '../../domain/entities/order_lookup.dart';
import '../bloc/order_details_state.dart';

class PurchaseDetailCubit
    extends SafeCubit<OrderDetailsState<PurchaseOrderDetail>> {
  final LoadPurchaseOrderDetailsUseCase _loadDetails;
  final CreatePurchaseOrderDetailUseCase _createDetail;
  final UpdatePurchaseOrderDetailUseCase _updateDetail;
  final DeletePurchaseOrderDetailUseCase _deleteDetail;
  final SearchRawMaterialsUseCase _searchRawMaterials;
  final SearchUnitsUseCase _searchUnits;
  int? _orderId;

  PurchaseDetailCubit(
    this._loadDetails,
    this._createDetail,
    this._updateDetail,
    this._deleteDetail,
    this._searchRawMaterials,
    this._searchUnits,
  ) : super(const OrderDetailsInitial());

  Future<void> load(int orderId, {int page = 1}) async {
    _orderId = orderId;
    safeEmit(
      OrderDetailsLoading(
        items: page == 1 ? const [] : state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadDetails(orderId: orderId, page: page);
    if (isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          OrderDetailsLoaded(
            items: page == 1 ? data.items : [...state.items, ...data.items],
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          OrderDetailsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    final orderId = _orderId;
    if (orderId == null ||
        !state.hasMore ||
        state is OrderDetailsLoading<PurchaseOrderDetail> ||
        state is OrderDetailsWorking<PurchaseOrderDetail>) {
      return;
    }
    await load(orderId, page: state.page + 1);
  }

  Future<bool> save({
    int? detailId,
    required PurchaseOrderDetailDraft draft,
  }) async {
    safeEmit(
      OrderDetailsWorking(
        activeId: detailId,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = detailId == null
        ? await _createDetail(draft)
        : await _updateDetail(detailId, draft);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess(:final data):
        final items = detailId == null
            ? [data, ...state.items]
            : state.items
                  .map((item) => item.id == data.id ? data : item)
                  .toList();
        safeEmit(
          OrderDetailsLoaded(
            items: items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          OrderDetailsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }

  Future<bool> delete(int id) async {
    safeEmit(
      OrderDetailsWorking(
        activeId: id,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _deleteDetail(id);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess():
        safeEmit(
          OrderDetailsLoaded(
            items: state.items.where((item) => item.id != id).toList(),
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          OrderDetailsFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }

  Future<List<OrderLookup>> searchRawMaterials(String query) async {
    final result = await _searchRawMaterials(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<List<OrderLookup>> searchUnits(String query) async {
    final result = await _searchUnits(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
