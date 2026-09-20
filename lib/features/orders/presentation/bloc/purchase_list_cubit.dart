import 'dart:async';
import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/usecases/load_purchase_orders_use_case.dart';
import '../../domain/usecases/delete_purchase_order_use_case.dart';
import '../../domain/usecases/search_suppliers_use_case.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/purchase_order_query.dart';
import '../../domain/entities/order_lookup.dart';
import '../bloc/orders_list_state.dart';

class PurchaseListCubit extends SafeCubit<OrdersListState<PurchaseOrder>> {
  final LoadPurchaseOrdersUseCase _loadOrders;
  final DeletePurchaseOrderUseCase _deleteOrder;
  final SearchSuppliersUseCase _searchSuppliers;
  int _requestId = 0;
  PurchaseOrderQuery _query = const PurchaseOrderQuery();

  PurchaseOrderQuery get query => _query;

  PurchaseListCubit(this._loadOrders, this._deleteOrder, this._searchSuppliers)
    : super(const OrdersListInitial());

  Future<void> load({String? search}) async {
    if (search != null) {
      _query = _copyPurchaseQuery(search: search, page: 1);
    }
    final requestId = ++_requestId;
    safeEmit(
      OrdersListLoading(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadOrders(_copyPurchaseQuery(page: 1));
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

  Future<void> applyFilters(PurchaseOrderQuery query) {
    _query = query;
    return load();
  }

  Future<void> setSearch(String value) {
    final normalized = value.trim();
    _query = PurchaseOrderQuery(
      search: normalized.isEmpty ? null : normalized,
      status: _query.status,
      isClosed: _query.isClosed,
      includeClosed: _query.includeClosed,
      supplierId: _query.supplierId,
      createdById: _query.createdById,
      createdAfter: _query.createdAfter,
      createdBefore: _query.createdBefore,
      expectedAfter: _query.expectedAfter,
      expectedBefore: _query.expectedBefore,
      ordering: _query.ordering,
    );
    return load();
  }

  Future<void> setStatus(String? status) {
    _query = PurchaseOrderQuery(
      search: _query.search,
      status: status,
      isClosed: _query.isClosed,
      includeClosed: _query.includeClosed,
      supplierId: _query.supplierId,
      createdById: _query.createdById,
      createdAfter: _query.createdAfter,
      createdBefore: _query.createdBefore,
      expectedAfter: _query.expectedAfter,
      expectedBefore: _query.expectedBefore,
      ordering: _query.ordering,
    );
    return load();
  }

  Future<void> setClosed(bool? isClosed) {
    _query = PurchaseOrderQuery(
      search: _query.search,
      status: _query.status,
      isClosed: isClosed,
      includeClosed: isClosed == null ? true : null,
      supplierId: _query.supplierId,
      createdById: _query.createdById,
      createdAfter: _query.createdAfter,
      createdBefore: _query.createdBefore,
      expectedAfter: _query.expectedAfter,
      expectedBefore: _query.expectedBefore,
      ordering: _query.ordering,
    );
    return load();
  }

  Future<List<OrderLookup>> searchSuppliers(String query) async {
    final result = await _searchSuppliers(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is OrdersListLoadingMore<PurchaseOrder>) {
      return;
    }
    final nextPage = state.page + 1;
    safeEmit(
      OrdersListLoadingMore(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _loadOrders(_copyPurchaseQuery(page: nextPage));
    if (isClosed) {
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

  PurchaseOrderQuery _copyPurchaseQuery({int? page, String? search}) {
    return PurchaseOrderQuery(
      page: page ?? _query.page,
      search: search ?? _query.search,
      status: _query.status,
      isClosed: _query.isClosed,
      includeClosed: _query.includeClosed,
      supplierId: _query.supplierId,
      createdById: _query.createdById,
      createdAfter: _query.createdAfter,
      createdBefore: _query.createdBefore,
      expectedAfter: _query.expectedAfter,
      expectedBefore: _query.expectedBefore,
      ordering: _query.ordering,
    );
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
