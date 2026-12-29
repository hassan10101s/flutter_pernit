import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_sales_orders_use_case.dart';
import '../../domain/usecases/delete_sales_order_use_case.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_order_query.dart';
import '../bloc/orders_list_state.dart';

class SalesListCubit extends SafeCubit<OrdersListState<SalesOrder>> {
  final LoadSalesOrdersUseCase _loadOrders;
  final DeleteSalesOrderUseCase _deleteOrder;
  int _requestId = 0;
  String? _search;
  String? _status;

  SalesListCubit(this._loadOrders, this._deleteOrder)
    : super(const OrdersListInitial());

  Future<void> load({String? search, String? status}) async {
    final query = search?.trim();
    _search = (query == null || query.isEmpty) ? null : query;
    _status = status;
    safeEmit(const OrdersListInitial());
    return refresh();
  }

  Future<void> refresh() async {
    final requestId = ++_requestId;
    safeEmit(
      OrdersListLoading(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadOrders(
      SalesOrderQuery(search: _search, status: _status),
    );
    if (requestId != _requestId || isClosed) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          OrdersListLoaded(
            items: data.items,
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          OrdersListFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> setSearch(String value) {
    final normalized = value.trim();
    return load(search: normalized, status: _status);
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is! OrdersListLoaded<SalesOrder>) {
      return;
    }
    final requestId = _requestId;
    final nextPage = state.page + 1;
    safeEmit(
      OrdersListLoadingMore(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadOrders(
      SalesOrderQuery(page: nextPage, search: _search, status: _status),
    );
    if (isClosed || requestId != _requestId) {
      return;
    }
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          OrdersListLoaded(
            items: [...state.items, ...data.items],
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          OrdersListFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<bool> delete(int id) async {
    safeEmit(
      OrdersListDeleting(
        deletingId: id,
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _deleteOrder(id);
    if (isClosed) {
      return false;
    }
    switch (result) {
      case ApiSuccess():
        safeEmit(
          OrdersListLoaded(
            items: state.items.where((item) => item.id != id).toList(),
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          OrdersListFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }
}
