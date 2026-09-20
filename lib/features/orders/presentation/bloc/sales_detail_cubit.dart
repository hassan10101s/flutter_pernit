import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_sales_order_details_use_case.dart';
import '../../domain/usecases/create_sales_order_detail_use_case.dart';
import '../../domain/usecases/update_sales_order_detail_use_case.dart';
import '../../domain/usecases/delete_sales_order_detail_use_case.dart';
import '../../domain/usecases/search_products_use_case.dart';
import '../../domain/entities/sales_order_detail.dart';
import '../../domain/entities/sales_order_detail_draft.dart';
import '../../domain/entities/order_lookup.dart';
import '../bloc/order_details_state.dart';

class SalesDetailCubit extends SafeCubit<OrderDetailsState<SalesOrderDetail>> {
  final LoadSalesOrderDetailsUseCase _loadDetails;
  final CreateSalesOrderDetailUseCase _createDetail;
  final UpdateSalesOrderDetailUseCase _updateDetail;
  final DeleteSalesOrderDetailUseCase _deleteDetail;
  final SearchProductsUseCase _searchProducts;
  int? _orderId;

  SalesDetailCubit(
    this._loadDetails,
    this._createDetail,
    this._updateDetail,
    this._deleteDetail,
    this._searchProducts,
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
        state is OrderDetailsLoading<SalesOrderDetail> ||
        state is OrderDetailsWorking<SalesOrderDetail>) {
      return;
    }
    await load(orderId, page: state.page + 1);
  }

  Future<bool> save({
    int? detailId,
    required SalesOrderDetailDraft draft,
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

  Future<List<OrderLookup>> searchProducts(String query) async {
    final result = await _searchProducts(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
