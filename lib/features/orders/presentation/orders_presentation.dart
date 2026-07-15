import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';

import '../../../core/bloc/safe_cubit.dart';
import '../../../core/di/dependency_injection.dart';
import '../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../auth/presentation/bloc/auth_session_state.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/localization/failure_message_localizer.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/routing/routes.dart';
import '../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../design_system/feedback/pernit_feedback.dart';
import '../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../design_system/tokens/pernit_colors.dart';
import '../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../design_system/widgets/pernit_button.dart';
import '../../../design_system/widgets/pernit_floating_action_button.dart';
import '../../../design_system/widgets/pernit_sheet_header.dart';
import '../domain/orders_domain.dart';

sealed class OrdersListState<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const OrdersListState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class OrdersListInitial<T> extends OrdersListState<T> {
  const OrdersListInitial();
}

final class OrdersListLoading<T> extends OrdersListState<T> {
  const OrdersListLoading({super.items, super.page, super.hasMore});
}

final class OrdersListLoaded<T> extends OrdersListState<T> {
  const OrdersListLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrdersListLoadingMore<T> extends OrdersListState<T> {
  const OrdersListLoadingMore({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrdersListDeleting<T> extends OrdersListState<T> {
  final int deletingId;

  const OrdersListDeleting({
    required this.deletingId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, deletingId];
}

final class OrdersListFailure<T> extends OrdersListState<T> {
  const OrdersListFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}

sealed class OrderDetailsState<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const OrderDetailsState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class OrderDetailsInitial<T> extends OrderDetailsState<T> {
  const OrderDetailsInitial();
}

final class OrderDetailsLoading<T> extends OrderDetailsState<T> {
  const OrderDetailsLoading({super.items, super.page, super.hasMore});
}

final class OrderDetailsLoaded<T> extends OrderDetailsState<T> {
  const OrderDetailsLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrderDetailsWorking<T> extends OrderDetailsState<T> {
  final int? activeId;

  const OrderDetailsWorking({
    this.activeId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, activeId];
}

final class OrderDetailsFailure<T> extends OrderDetailsState<T> {
  const OrderDetailsFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}

sealed class OrderFormState<T> extends Equatable {
  final T? item;
  final Failure? failure;
  final Map<String, Object?>? draftPayload;

  const OrderFormState({this.item, this.failure, this.draftPayload});

  @override
  List<Object?> get props => [item, failure, draftPayload];
}

final class OrderFormInitial<T> extends OrderFormState<T> {
  const OrderFormInitial();
}

final class OrderFormLoading<T> extends OrderFormState<T> {
  const OrderFormLoading();
}

final class OrderFormReady<T> extends OrderFormState<T> {
  const OrderFormReady({super.item, super.draftPayload});
}

final class OrderFormSubmitting<T> extends OrderFormState<T> {
  const OrderFormSubmitting({super.item, super.draftPayload});
}

final class OrderFormSuccess<T> extends OrderFormState<T> {
  const OrderFormSuccess(T item) : super(item: item);
}

final class OrderFormFailure<T> extends OrderFormState<T> {
  const OrderFormFailure(Failure failure, {super.item, super.draftPayload})
    : super(failure: failure);
}

sealed class OrderActionState<T> extends Equatable {
  final T? item;
  final Failure? failure;

  const OrderActionState({this.item, this.failure});

  @override
  List<Object?> get props => [item, failure];
}

final class OrderActionInitial<T> extends OrderActionState<T> {
  const OrderActionInitial();
}

final class OrderActionLoading<T> extends OrderActionState<T> {
  const OrderActionLoading();
}

final class OrderActionReady<T> extends OrderActionState<T> {
  const OrderActionReady(T item) : super(item: item);
}

final class OrderActionSubmitting<T> extends OrderActionState<T> {
  const OrderActionSubmitting(T item) : super(item: item);
}

final class OrderActionSuccess<T> extends OrderActionState<T> {
  const OrderActionSuccess(T item) : super(item: item);
}

final class OrderActionFailure<T> extends OrderActionState<T> {
  const OrderActionFailure(Failure failure, {super.item})
    : super(failure: failure);
}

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

class SalesListCubit extends SafeCubit<OrdersListState<SalesOrder>> {
  final LoadSalesOrdersUseCase _loadOrders;
  final DeleteSalesOrderUseCase _deleteOrder;
  int _requestId = 0;
  String? _search;
  String? _status;

  SalesListCubit(this._loadOrders, this._deleteOrder)
    : super(const OrdersListInitial());

  Future<void> load({String? search, String? status}) async {
    _search = search;
    _status = status;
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

  Future<void> loadMore() async {
    if (!state.hasMore || state is OrdersListLoadingMore<SalesOrder>) {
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
    final result = await _loadOrders(
      SalesOrderQuery(page: nextPage, search: _search, status: _status),
    );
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

class PurchaseListScreen extends StatelessWidget {
  const PurchaseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PurchaseListCubit>()..load(),
      child: const _PurchaseListView(),
    );
  }
}

class _PurchaseListView extends StatefulWidget {
  const _PurchaseListView();

  @override
  State<_PurchaseListView> createState() => _PurchaseListViewState();
}

class _PurchaseListViewState extends State<_PurchaseListView> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.purchaseOrdersTitle)),
      floatingActionButton: _hasPermission('erpsystem.add_purchaseorder')
          ? PernitFloatingActionButton(
              heroTag: 'purchase-list-create',
              tooltip: l10n.purchaseOrderCreate,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.purchaseOrderForm,
                );
                if (changed == true && context.mounted) {
                  context.read<PurchaseListCubit>().load();
                }
              },
              icon: Icons.add_rounded,
            )
          : null,
      body: Column(
        children: [
          _PurchaseFilterBar(
            searchController: _searchController,
            onSearchChanged: _onSearchChanged,
          ),
          Expanded(
            child:
                BlocConsumer<PurchaseListCubit, OrdersListState<PurchaseOrder>>(
                  listener: (context, state) {
                    if (state.failure != null) {
                      _showFailure(context, state.failure!);
                    }
                  },
                  builder: (context, state) => _OrdersListBody<PurchaseOrder>(
                    state: state,
                    emptyText: l10n.purchaseOrderNoOrders,
                    onRefresh: () => context.read<PurchaseListCubit>().load(),
                    onLoadMore: () =>
                        context.read<PurchaseListCubit>().loadMore(),
                    itemBuilder: (order) => _PurchaseOrderTile(order: order),
                  ),
                ),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) context.read<PurchaseListCubit>().setSearch(value);
    });
  }
}

class _PurchaseFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const _PurchaseFilterBar({
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              labelText: l10n.commonSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        onSearchChanged('');
                      },
                      icon: const Icon(Icons.clear_rounded),
                    ),
            ),
          ),
          SizedBox(height: 8.h),
          BlocBuilder<PurchaseListCubit, OrdersListState<PurchaseOrder>>(
            builder: (context, _) {
              final query = cubit.query;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderAll),
                      selected: query.isClosed == null,
                      onSelected: (_) => cubit.setClosed(null),
                    ),
                    SizedBox(width: 6.w),
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderOpen),
                      selected: query.isClosed == false,
                      onSelected: (_) => cubit.setClosed(false),
                    ),
                    SizedBox(width: 6.w),
                    ChoiceChip(
                      label: Text(l10n.purchaseOrderClosed),
                      selected: query.isClosed == true,
                      onSelected: (_) => cubit.setClosed(true),
                    ),
                    for (final status in const [
                      'draft',
                      'ordered',
                      'received',
                      'cancelled',
                    ]) ...[
                      SizedBox(width: 6.w),
                      FilterChip(
                        label: Text(_purchaseStatusLabel(l10n, status)),
                        selected: query.status == status,
                        onSelected: (selected) =>
                            cubit.setStatus(selected ? status : null),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 6.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => _showPurchaseAdvancedFilters(context),
              icon: const Icon(Icons.tune_rounded),
              label: Text(l10n.purchaseOrderAdvancedFilters),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showPurchaseAdvancedFilters(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<PurchaseListCubit>(),
      child: const _PurchaseAdvancedFiltersSheet(),
    ),
  );
}

class _PurchaseAdvancedFiltersSheet extends StatefulWidget {
  const _PurchaseAdvancedFiltersSheet();

  @override
  State<_PurchaseAdvancedFiltersSheet> createState() =>
      _PurchaseAdvancedFiltersSheetState();
}

class _PurchaseAdvancedFiltersSheetState
    extends State<_PurchaseAdvancedFiltersSheet> {
  final _createdAfter = TextEditingController();
  final _createdBefore = TextEditingController();
  final _expectedAfter = TextEditingController();
  final _expectedBefore = TextEditingController();
  OrderLookup? _supplier;
  String? _error;

  @override
  void initState() {
    super.initState();
    final query = context.read<PurchaseListCubit>().query;
    if (query.supplierId != null) {
      _supplier = OrderLookup(
        id: query.supplierId!,
        label: query.supplierId.toString(),
      );
    }
    _createdAfter.text = _dateText(query.createdAfter) ?? '';
    _createdBefore.text = _dateText(query.createdBefore) ?? '';
    _expectedAfter.text = _dateText(query.expectedAfter) ?? '';
    _expectedBefore.text = _dateText(query.expectedBefore) ?? '';
  }

  @override
  void dispose() {
    _createdAfter.dispose();
    _createdBefore.dispose();
    _expectedAfter.dispose();
    _expectedBefore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        14.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PernitSheetHeader(title: l10n.purchaseOrderAdvancedFilters),
            SizedBox(height: 12.h),
            PernitLookupAutocompleteField<int>(
              key: ValueKey(_supplier?.id),
              fetchItems: (query) async => (await cubit.searchSuppliers(
                query,
              )).map(_lookupItem).toList(growable: false),
              selectedItem: _supplier == null ? null : _lookupItem(_supplier!),
              onSelected: (item) => setState(() {
                _supplier = OrderLookup(id: item.value, label: item.label);
              }),
              onCleared: () => setState(() => _supplier = null),
              labelText: l10n.purchaseOrderSupplier,
              hintText: l10n.purchaseOrderSupplierHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _createdAfter,
              label: l10n.purchaseOrderCreatedAfter,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _createdBefore,
              label: l10n.purchaseOrderCreatedBefore,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _expectedAfter,
              label: l10n.purchaseOrderExpectedAfter,
            ),
            SizedBox(height: 10.h),
            _PurchaseDateFilterField(
              controller: _expectedBefore,
              label: l10n.purchaseOrderExpectedBefore,
            ),
            if (_error != null) ...[
              SizedBox(height: 8.h),
              Text(
                _error!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
              ),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _clear,
                    child: Text(l10n.purchaseOrderClearFilters),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: PernitButton(
                    label: l10n.commonFilter,
                    icon: Icons.filter_alt_outlined,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _apply() async {
    final dates = [
      _parseDate(_createdAfter.text),
      _parseDate(_createdBefore.text),
      _parseDate(_expectedAfter.text),
      _parseDate(_expectedBefore.text),
    ];
    final texts = [
      _createdAfter.text,
      _createdBefore.text,
      _expectedAfter.text,
      _expectedBefore.text,
    ];
    if ([
      for (var i = 0; i < texts.length; i++)
        if (texts[i].trim().isNotEmpty && dates[i] == null) i,
    ].isNotEmpty) {
      setState(() => _error = AppLocalizations.of(context)!.entryInvalidDate);
      return;
    }
    final cubit = context.read<PurchaseListCubit>();
    final current = cubit.query;
    await cubit.applyFilters(
      PurchaseOrderQuery(
        search: current.search,
        status: current.status,
        isClosed: current.isClosed,
        includeClosed: current.includeClosed,
        supplierId: _supplier?.id,
        createdAfter: dates[0],
        createdBefore: dates[1],
        expectedAfter: dates[2],
        expectedBefore: dates[3],
        ordering: current.ordering,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _clear() async {
    final cubit = context.read<PurchaseListCubit>();
    final current = cubit.query;
    await cubit.applyFilters(
      PurchaseOrderQuery(
        search: current.search,
        status: current.status,
        isClosed: current.isClosed,
        includeClosed: current.includeClosed,
        ordering: current.ordering,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }
}

class _PurchaseDateFilterField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const _PurchaseDateFilterField({
    required this.controller,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.datetime,
      decoration: InputDecoration(
        labelText: label,
        hintText: AppLocalizations.of(context)!.purchaseOrderExpectedDateHint,
        prefixIcon: const Icon(Icons.event_outlined),
      ),
    );
  }
}

class _PurchaseOrderTile extends StatelessWidget {
  final PurchaseOrder order;

  const _PurchaseOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseListCubit>();
    return _EntityCard(
      title: order.supplierName,
      subtitle:
          _dateText(order.expectedDate) ??
          l10n.entryIdPrefix(order.id.toString()),
      leading: Icons.shopping_cart_outlined,
      trailing: [
        if (!order.isClosed && _hasPermission('erpsystem.change_purchaseorder'))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () async {
              final changed = await Navigator.pushNamed(
                context,
                Routes.purchaseOrderForm,
                arguments: order.id,
              );
              if (changed == true && context.mounted) {
                cubit.load();
              }
            },
            icon: Icons.edit_outlined,
          ),
        if (_hasPermission('erpsystem.delete_purchaseorder'))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await _confirm(context, l10n.purchaseOrderDeleteConfirm)) {
                await cubit.delete(order.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
      footer: [
        PernitStatusBadge(
          label: _purchaseStatusLabel(l10n, order.status),
          tone: order.status == 'cancelled'
              ? PernitStatusBadgeTone.danger
              : order.status == 'received'
              ? PernitStatusBadgeTone.success
              : PernitStatusBadgeTone.pending,
        ),
        PernitStatusBadge(
          label: order.isClosed
              ? l10n.purchaseOrderClosed
              : l10n.purchaseOrderOpen,
          tone: order.isClosed
              ? PernitStatusBadgeTone.neutral
              : PernitStatusBadgeTone.success,
        ),
        _SmallInfo(
          '${l10n.purchaseOrderTotalQuantity}: ${order.totalQuantity}',
        ),
        _SmallInfo('${l10n.purchaseOrderTotalAmount}: ${order.totalAmount}'),
        if (order.createdByUsername != null)
          _SmallInfo(
            '${l10n.purchaseOrderCreatedBy}: ${order.createdByUsername}',
          ),
      ],
      onTap: () => Navigator.pushNamed(
        context,
        Routes.purchaseOrderDetail,
        arguments: order.id,
      ),
    );
  }
}

class PurchaseFormScreen extends StatelessWidget {
  final int? orderId;

  const PurchaseFormScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<PurchaseFormCubit>();
        final id = orderId;
        if (id != null) {
          cubit.load(id);
        }
        return cubit;
      },
      child: _PurchaseFormView(orderId: orderId),
    );
  }
}

class _PurchaseFormView extends StatefulWidget {
  final int? orderId;

  const _PurchaseFormView({required this.orderId});

  @override
  State<_PurchaseFormView> createState() => _PurchaseFormViewState();
}

class _PurchaseFormViewState extends State<_PurchaseFormView> {
  final _expectedDateController = TextEditingController();
  final _notesController = TextEditingController();
  OrderLookup? _supplier;
  String _status = 'draft';
  bool _initialized = false;

  @override
  void dispose() {
    _expectedDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initialize(PurchaseOrder? order) {
    if (_initialized || order == null) {
      return;
    }
    _initialized = true;
    _supplier = OrderLookup(id: order.supplierId, label: order.supplierName);
    _status = order.status;
    _expectedDateController.text = _dateText(order.expectedDate) ?? '';
    _notesController.text = order.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<PurchaseFormCubit, OrderFormState<PurchaseOrder>>(
      listener: (context, state) {
        if (state is OrderFormSuccess<PurchaseOrder>) {
          Navigator.of(context).pop(true);
        } else if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        final current = state.item;
        _initialize(current);
        final isSubmitting = state is OrderFormSubmitting<PurchaseOrder>;
        final isInitialEditLoad =
            widget.orderId != null &&
            state is OrderFormLoading<PurchaseOrder> &&
            current == null;
        if (isInitialEditLoad) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.orderId == null
                  ? l10n.purchaseOrderCreate
                  : l10n.purchaseOrderEdit,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_supplier?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<PurchaseFormCubit>()
                        .searchSuppliers(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _supplier == null
                      ? null
                      : _lookupItem(_supplier!),
                  onSelected: (item) {
                    setState(() {
                      _supplier = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _supplier = null),
                  labelText: l10n.purchaseOrderSupplier,
                  hintText: l10n.purchaseOrderSupplierHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderStatus,
                  ),
                  items: [
                    for (final status in const [
                      'draft',
                      'ordered',
                      'received',
                      'cancelled',
                    ])
                      DropdownMenuItem(
                        value: status,
                        child: Text(_purchaseStatusLabel(l10n, status)),
                      ),
                  ],
                  onChanged: current?.isClosed == true || isSubmitting
                      ? null
                      : (value) {
                          if (value != null) setState(() => _status = value);
                        },
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _expectedDateController,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderExpectedDate,
                    hintText: l10n.purchaseOrderExpectedDateHint,
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderNotes,
                    hintText: l10n.purchaseOrderNotesHint,
                  ),
                  minLines: 3,
                  maxLines: 5,
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.purchaseOrderSave,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting || current?.isClosed == true
                      ? null
                      : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final supplier = _supplier;
    if (supplier == null) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    context.read<PurchaseFormCubit>().submit(
      id: widget.orderId,
      draft: PurchaseOrderDraft(
        supplierId: supplier.id,
        status: _status,
        expectedDate: _parseDate(_expectedDateController.text),
        notes: _notesController.text,
      ),
    );
  }
}

class PurchaseDetailScreen extends StatelessWidget {
  final int orderId;

  const PurchaseDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PurchaseDetailCubit>()..load(orderId)),
        BlocProvider(
          create: (_) => sl<PurchaseLifecycleCubit>()..load(orderId),
        ),
      ],
      child: _PurchaseDetailView(orderId: orderId),
    );
  }
}

class _PurchaseDetailView extends StatelessWidget {
  final int orderId;

  const _PurchaseDetailView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseDetailCubit>();
    return BlocConsumer<
      PurchaseLifecycleCubit,
      OrderActionState<PurchaseOrder>
    >(
      listener: (context, state) {
        if (state.failure != null) _showFailure(context, state.failure!);
      },
      builder: (context, lifecycleState) {
        final order = lifecycleState.item;
        final isWorking =
            lifecycleState is OrderActionSubmitting<PurchaseOrder>;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.purchaseOrdersTitle),
            actions: [
              if (order != null &&
                  _hasPermission(
                    order.isClosed
                        ? 'erpsystem.reopen_purchaseorder'
                        : 'erpsystem.close_purchaseorder',
                  ))
                IconButton(
                  tooltip: order.isClosed
                      ? l10n.purchaseOrderReopen
                      : l10n.purchaseOrderClose,
                  onPressed: isWorking
                      ? null
                      : () => _changeLifecycle(context, order),
                  icon: Icon(
                    order.isClosed
                        ? Icons.lock_open_outlined
                        : Icons.lock_outline_rounded,
                  ),
                ),
            ],
          ),
          floatingActionButton:
              order != null &&
                  !order.isClosed &&
                  _hasPermission('erpsystem.add_purchaseorderdetail')
              ? PernitFloatingActionButton(
                  heroTag: 'purchase-detail-create',
                  tooltip: l10n.purchaseOrderDetailCreate,
                  onPressed: () =>
                      _showPurchaseDetailSheet(context, orderId: orderId),
                  icon: Icons.add_rounded,
                )
              : null,
          body: Column(
            children: [
              if (order != null) _PurchaseOrderHeader(order: order),
              Expanded(
                child:
                    BlocConsumer<
                      PurchaseDetailCubit,
                      OrderDetailsState<PurchaseOrderDetail>
                    >(
                      listener: (context, state) {
                        if (state.failure != null) {
                          _showFailure(context, state.failure!);
                        }
                      },
                      builder: (context, state) =>
                          _DetailsBody<PurchaseOrderDetail>(
                            state: state,
                            emptyText: l10n.purchaseOrderDetailNoItems,
                            onRefresh: () async {
                              await Future.wait([
                                cubit.load(orderId),
                                context.read<PurchaseLifecycleCubit>().load(
                                  orderId,
                                ),
                              ]);
                            },
                            onLoadMore: cubit.loadMore,
                            itemBuilder: (detail) => _PurchaseDetailTile(
                              detail: detail,
                              orderId: orderId,
                            ),
                          ),
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changeLifecycle(
    BuildContext context,
    PurchaseOrder order,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final prompt = await _promptPurchaseLifecycleReason(
      context,
      closing: !order.isClosed,
    );
    if (prompt == null || !context.mounted) return;
    final lifecycle = context.read<PurchaseLifecycleCubit>();
    final succeeded = order.isClosed
        ? await lifecycle.reopenOrder(order.id, reason: prompt)
        : await lifecycle.closeOrder(order.id, reason: prompt);
    if (succeeded && context.mounted) {
      await context.read<PurchaseDetailCubit>().load(order.id);
      if (context.mounted) {
        PernitFeedback.success(
          context,
          order.isClosed
              ? l10n.purchaseOrderReopenSuccess
              : l10n.purchaseOrderCloseSuccess,
        );
      }
    }
  }
}

class _PurchaseOrderHeader extends StatelessWidget {
  final PurchaseOrder order;

  const _PurchaseOrderHeader({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.supplierName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              PernitStatusBadge(
                label: order.isClosed
                    ? l10n.purchaseOrderClosed
                    : l10n.purchaseOrderOpen,
                tone: order.isClosed
                    ? PernitStatusBadgeTone.neutral
                    : PernitStatusBadgeTone.success,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              _SmallInfo(_purchaseStatusLabel(l10n, order.status)),
              _SmallInfo(
                '${l10n.purchaseOrderTotalQuantity}: ${order.totalQuantity}',
              ),
              _SmallInfo(
                '${l10n.purchaseOrderTotalAmount}: ${order.totalAmount}',
              ),
              if (order.createdByUsername != null)
                _SmallInfo(
                  '${l10n.purchaseOrderCreatedBy}: ${order.createdByUsername}',
                ),
            ],
          ),
          if (order.isClosed) ...[
            SizedBox(height: 8.h),
            Text(
              l10n.purchaseOrderClosedReadOnly,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _PurchaseDetailTile extends StatelessWidget {
  final PurchaseOrderDetail detail;
  final int orderId;

  const _PurchaseDetailTile({required this.detail, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PurchaseDetailCubit>();
    return _EntityCard(
      title: detail.rawMaterialName,
      subtitle:
          '${l10n.purchaseOrderDetailQuantity}: ${detail.quantity} ${detail.unitName}',
      leading: Icons.inventory_2_outlined,
      footer: [
        _SmallInfo(
          '${l10n.purchaseOrderReceivedQuantity}: ${detail.receivedQuantity}',
        ),
        _SmallInfo('${l10n.purchaseOrderAvailable}: ${detail.available}'),
        if (detail.priceUnit != null)
          Directionality(
            textDirection: TextDirection.ltr,
            child: _SmallInfo(detail.priceUnit!),
          ),
      ],
      trailing: [
        if (!detail.purchaseOrderIsClosed) ...[
          if (_hasPermission('erpsystem.change_purchaseorderdetail'))
            PernitActionIconButton(
              tooltip: l10n.screenEditAction,
              onPressed: () => _showPurchaseDetailSheet(
                context,
                orderId: orderId,
                detail: detail,
              ),
              icon: Icons.edit_outlined,
            ),
          if (_hasPermission('erpsystem.delete_purchaseorderdetail'))
            PernitActionIconButton(
              tooltip: l10n.screenDeleteAction,
              onPressed: () async {
                if (await _confirm(
                  context,
                  l10n.purchaseOrderDetailDeleteConfirm,
                )) {
                  await cubit.delete(detail.id);
                }
              },
              icon: Icons.delete_outline,
            ),
        ],
      ],
    );
  }
}

class SalesListScreen extends StatelessWidget {
  const SalesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesListCubit>()..load(),
      child: const _SalesListView(),
    );
  }
}

class _SalesListView extends StatelessWidget {
  const _SalesListView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesOrdersTitle)),
      floatingActionButton: _hasPermission('erpsystem.add_salesorder')
          ? PernitFloatingActionButton(
              heroTag: 'sales-list-create',
              tooltip: l10n.salesOrderCreate,
              onPressed: () async {
                final changed = await Navigator.pushNamed(
                  context,
                  Routes.salesOrderForm,
                );
                if (changed == true && context.mounted) {
                  context.read<SalesListCubit>().load();
                }
              },
              icon: Icons.add_rounded,
            )
          : null,
      body: BlocConsumer<SalesListCubit, OrdersListState<SalesOrder>>(
        listener: (context, state) {
          if (state.failure != null) {
            _showFailure(context, state.failure!);
          }
        },
        builder: (context, state) => _OrdersListBody<SalesOrder>(
          state: state,
          emptyText: l10n.salesOrderNoOrders,
          onRefresh: () => context.read<SalesListCubit>().load(),
          onLoadMore: () => context.read<SalesListCubit>().loadMore(),
          itemBuilder: (order) => _SalesOrderTile(order: order),
        ),
      ),
    );
  }
}

class _SalesOrderTile extends StatelessWidget {
  final SalesOrder order;

  const _SalesOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesListCubit>();
    return _EntityCard(
      title: order.orderNo,
      subtitle: order.customerName,
      leading: Icons.point_of_sale_outlined,
      badge: _StatusBadge(status: order.status),
      footer: [
        if (order.deliveryDate != null)
          _SmallInfo(_dateText(order.deliveryDate)!),
        if (order.totalOrdered != null)
          _SmallInfo('${l10n.salesOrderTotalOrdered}: ${order.totalOrdered}'),
        if (order.totalLoaded != null)
          _SmallInfo('${l10n.salesOrderTotalLoaded}: ${order.totalLoaded}'),
      ],
      trailing: [
        PernitActionIconButton(
          tooltip: l10n.salesOrderStatusTitle,
          onPressed: () => Navigator.pushNamed(
            context,
            Routes.salesOrderStatus,
            arguments: order.id,
          ),
          icon: Icons.tune_outlined,
        ),
        if (_hasPermission('erpsystem.change_salesorder'))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () async {
              final changed = await Navigator.pushNamed(
                context,
                Routes.salesOrderForm,
                arguments: order.id,
              );
              if (changed == true && context.mounted) {
                cubit.load();
              }
            },
            icon: Icons.edit_outlined,
          ),
        if (_hasPermission('erpsystem.delete_salesorder'))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await _confirm(context, l10n.salesOrderDeleteConfirm)) {
                await cubit.delete(order.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
      onTap: () => Navigator.pushNamed(
        context,
        Routes.salesOrderDetail,
        arguments: order.id,
      ),
    );
  }
}

class SalesFormScreen extends StatelessWidget {
  final int? orderId;

  const SalesFormScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<SalesFormCubit>();
        final id = orderId;
        if (id != null) {
          cubit.load(id);
        }
        return cubit;
      },
      child: _SalesFormView(orderId: orderId),
    );
  }
}

class _SalesFormView extends StatefulWidget {
  final int? orderId;

  const _SalesFormView({required this.orderId});

  @override
  State<_SalesFormView> createState() => _SalesFormViewState();
}

class _SalesFormViewState extends State<_SalesFormView> {
  static const _statuses = [
    'draft',
    'confirmed',
    'loading',
    'completed',
    'partial',
    'cancelled',
  ];

  final _orderNoController = TextEditingController();
  final _deliveryDateController = TextEditingController();
  final _totalOrderedController = TextEditingController();
  final _totalLoadedController = TextEditingController();
  final _notesController = TextEditingController();
  OrderLookup? _customer;
  OrderLookup? _warehouse;
  String _status = 'draft';
  bool _initialized = false;

  @override
  void dispose() {
    _orderNoController.dispose();
    _deliveryDateController.dispose();
    _totalOrderedController.dispose();
    _totalLoadedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initialize(SalesOrder? order) {
    if (_initialized || order == null) {
      return;
    }
    _initialized = true;
    _orderNoController.text = order.orderNo;
    _deliveryDateController.text = _dateText(order.deliveryDate) ?? '';
    _totalOrderedController.text = order.totalOrdered ?? '';
    _totalLoadedController.text = order.totalLoaded ?? '';
    _notesController.text = order.notes ?? '';
    _status = order.status;
    _customer = OrderLookup(id: order.customerId, label: order.customerName);
    _warehouse = OrderLookup(
      id: order.warehouseSourceId,
      label: order.warehouseSourceName ?? order.warehouseSourceId.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<SalesFormCubit, OrderFormState<SalesOrder>>(
      listener: (context, state) {
        if (state is OrderFormSuccess<SalesOrder>) {
          Navigator.of(context).pop(true);
        } else if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        _initialize(state.item);
        final isSubmitting = state is OrderFormSubmitting<SalesOrder>;
        final isInitialEditLoad =
            widget.orderId != null &&
            state is OrderFormLoading<SalesOrder> &&
            state.item == null;
        if (isInitialEditLoad) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.orderId == null
                  ? l10n.salesOrderCreate
                  : l10n.salesOrderEdit,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _orderNoController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderOrderNo,
                    hintText: l10n.salesOrderOrderNoHint,
                  ),
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_customer?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<SalesFormCubit>()
                        .searchCustomers(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _customer == null
                      ? null
                      : _lookupItem(_customer!),
                  onSelected: (item) {
                    setState(() {
                      _customer = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _customer = null),
                  labelText: l10n.salesOrderCustomer,
                  hintText: l10n.salesOrderCustomerHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_warehouse?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<SalesFormCubit>()
                        .searchWarehouses(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _warehouse == null
                      ? null
                      : _lookupItem(_warehouse!),
                  onSelected: (item) {
                    setState(() {
                      _warehouse = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _warehouse = null),
                  labelText: l10n.salesOrderWarehouseSource,
                  hintText: l10n.salesOrderWarehouseSourceHint,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureUnknown,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _statuses.contains(_status) ? _status : 'draft',
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderStatusTitle,
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: (value) =>
                      setState(() => _status = value ?? 'draft'),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _deliveryDateController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderDeliveryDate,
                    hintText: l10n.salesOrderDeliveryDateHint,
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _totalOrderedController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderTotalOrdered,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _totalLoadedController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderTotalLoaded,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderNotes,
                    hintText: l10n.salesOrderNotesHint,
                  ),
                  minLines: 3,
                  maxLines: 5,
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.salesOrderSave,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final customer = _customer;
    final warehouse = _warehouse;
    if (customer == null ||
        warehouse == null ||
        _orderNoController.text.trim().isEmpty) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    context.read<SalesFormCubit>().submit(
      id: widget.orderId,
      draft: SalesOrderDraft(
        orderNo: _orderNoController.text,
        customerId: customer.id,
        warehouseSourceId: warehouse.id,
        status: _status,
        deliveryDate: _parseDate(_deliveryDateController.text),
        totalOrdered: _totalOrderedController.text,
        totalLoaded: _totalLoadedController.text,
        notes: _notesController.text,
      ),
    );
  }
}

class SalesDetailScreen extends StatelessWidget {
  final int orderId;

  const SalesDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesDetailCubit>()..load(orderId),
      child: _SalesDetailView(orderId: orderId),
    );
  }
}

class _SalesDetailView extends StatelessWidget {
  final int orderId;

  const _SalesDetailView({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesDetailCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesOrdersTitle)),
      floatingActionButton: _hasPermission('erpsystem.add_salesorderdetail')
          ? PernitFloatingActionButton(
              heroTag: 'sales-detail-create',
              tooltip: l10n.salesOrderDetailCreate,
              onPressed: () => _showSalesDetailSheet(context, orderId: orderId),
              icon: Icons.add_rounded,
            )
          : null,
      body: BlocConsumer<SalesDetailCubit, OrderDetailsState<SalesOrderDetail>>(
        listener: (context, state) {
          if (state.failure != null) {
            _showFailure(context, state.failure!);
          }
        },
        builder: (context, state) => _DetailsBody<SalesOrderDetail>(
          state: state,
          emptyText: l10n.salesOrderDetailNoItems,
          onRefresh: () => cubit.load(orderId),
          onLoadMore: cubit.loadMore,
          itemBuilder: (detail) =>
              _SalesDetailTile(detail: detail, orderId: orderId),
        ),
      ),
    );
  }
}

class _SalesDetailTile extends StatelessWidget {
  final SalesOrderDetail detail;
  final int orderId;

  const _SalesDetailTile({required this.detail, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SalesDetailCubit>();
    return _EntityCard(
      title: detail.productName,
      subtitle: '${l10n.salesOrderDetailQuantity}: ${detail.quantity}',
      leading: Icons.inventory_outlined,
      footer: [
        _SmallInfo(
          '${l10n.salesOrderLoadedQuantity}: ${detail.loadedQuantity}',
        ),
        if (detail.priceUnit != null)
          Directionality(
            textDirection: TextDirection.ltr,
            child: _SmallInfo(detail.priceUnit!),
          ),
      ],
      trailing: [
        if (_hasPermission('erpsystem.change_salesorderdetail'))
          PernitActionIconButton(
            tooltip: l10n.screenEditAction,
            onPressed: () => _showSalesDetailSheet(
              context,
              orderId: orderId,
              detail: detail,
            ),
            icon: Icons.edit_outlined,
          ),
        if (_hasPermission('erpsystem.delete_salesorderdetail'))
          PernitActionIconButton(
            tooltip: l10n.screenDeleteAction,
            onPressed: () async {
              if (await _confirm(context, l10n.salesOrderDetailDeleteConfirm)) {
                await cubit.delete(detail.id);
              }
            },
            icon: Icons.delete_outline,
          ),
      ],
    );
  }
}

class SalesStatusScreen extends StatelessWidget {
  final int orderId;

  const SalesStatusScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesStatusCubit>()..load(orderId),
      child: _SalesStatusView(orderId: orderId),
    );
  }
}

class _SalesStatusView extends StatefulWidget {
  final int orderId;

  const _SalesStatusView({required this.orderId});

  @override
  State<_SalesStatusView> createState() => _SalesStatusViewState();
}

class _SalesStatusViewState extends State<_SalesStatusView> {
  static const _statuses = [
    'draft',
    'confirmed',
    'loading',
    'completed',
    'partial',
    'cancelled',
  ];

  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<SalesStatusCubit, OrderActionState<SalesOrder>>(
      listener: (context, state) {
        if (state is OrderActionSuccess<SalesOrder>) {
          _showText(
            context,
            l10n.salesOrderStatusSuccess,
            tone: PernitFeedbackTone.success,
          );
        } else if (state.failure != null) {
          _showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        final order = state.item;
        final isSubmitting = state is OrderActionSubmitting<SalesOrder>;
        if (state is OrderActionLoading<SalesOrder> && order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (order == null) {
          return _ErrorScaffold(
            title: l10n.salesOrderStatusTitle,
            message: l10n.failureUnknown,
            onRetry: () =>
                context.read<SalesStatusCubit>().load(widget.orderId),
          );
        }
        _selectedStatus ??= _validDropdownValue(order.status, _statuses);

        return Scaffold(
          appBar: AppBar(title: Text(l10n.salesOrderStatusTitle)),
          body: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EntityCard(
                  title: order.orderNo,
                  subtitle: order.customerName,
                  leading: Icons.point_of_sale_outlined,
                  badge: _StatusBadge(status: order.status),
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _validDropdownValue(_selectedStatus, _statuses),
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderStatusCurrent,
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: isSubmitting
                      ? null
                      : (value) => setState(() => _selectedStatus = value),
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.salesOrderStatusUpdate,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    final status = _selectedStatus;
    if (status == null) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (await _confirm(context, l10n.salesOrderStatusConfirm(status))) {
      if (!mounted) {
        return;
      }
      await context.read<SalesStatusCubit>().updateStatus(
        widget.orderId,
        status,
      );
    }
  }
}

class _OrdersListBody<T> extends StatelessWidget {
  final OrdersListState<T> state;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final Widget Function(T item) itemBuilder;

  const _OrdersListBody({
    required this.state,
    required this.emptyText,
    required this.onRefresh,
    required this.onLoadMore,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (state is OrdersListLoading<T> && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(12.r),
          children: [_EmptyState(message: emptyText)],
        ),
      );
    }
    final isLoadingMore = state is OrdersListLoadingMore<T>;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: EdgeInsets.all(12.r),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < state.items.length) {
            return itemBuilder(state.items[index]);
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: PernitButton(
                label: AppLocalizations.of(context)!.rawWorkflowLoadMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: isLoadingMore,
                onPressed: isLoadingMore ? null : onLoadMore,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailsBody<T> extends StatelessWidget {
  final OrderDetailsState<T> state;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final Widget Function(T item) itemBuilder;

  const _DetailsBody({
    required this.state,
    required this.emptyText,
    required this.onRefresh,
    required this.onLoadMore,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (state is OrderDetailsLoading<T> && state.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(12.r),
          children: [_EmptyState(message: emptyText)],
        ),
      );
    }
    final isLoadingMore = state is OrderDetailsLoading<T>;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: EdgeInsets.all(12.r),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < state.items.length) {
            return itemBuilder(state.items[index]);
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: PernitButton(
                label: AppLocalizations.of(context)!.rawWorkflowLoadMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: isLoadingMore,
                onPressed: isLoadingMore ? null : onLoadMore,
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _showPurchaseDetailSheet(
  BuildContext context, {
  required int orderId,
  PurchaseOrderDetail? detail,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<PurchaseDetailCubit>(),
      child: _PurchaseDetailSheet(orderId: orderId, detail: detail),
    ),
  );
}

class _PurchaseDetailSheet extends StatefulWidget {
  final int orderId;
  final PurchaseOrderDetail? detail;

  const _PurchaseDetailSheet({required this.orderId, this.detail});

  @override
  State<_PurchaseDetailSheet> createState() => _PurchaseDetailSheetState();
}

class _PurchaseDetailSheetState extends State<_PurchaseDetailSheet> {
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  OrderLookup? _rawMaterial;
  OrderLookup? _unit;

  @override
  void initState() {
    super.initState();
    final detail = widget.detail;
    if (detail != null) {
      _rawMaterial = OrderLookup(
        id: detail.rawMaterialId,
        label: detail.rawMaterialName,
      );
      _unit = OrderLookup(id: detail.unitId, label: detail.unitName);
      _quantityController.text = detail.quantity;
      _priceController.text = detail.priceUnit ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.detail != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeader(
              title: isEdit
                  ? l10n.purchaseOrderDetailEdit
                  : l10n.purchaseOrderDetailCreate,
            ),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<PurchaseDetailCubit>()
                    .searchRawMaterials(query);
                return items.map(_lookupItem).toList(growable: false);
              },
              selectedItem: _rawMaterial == null
                  ? null
                  : _lookupItem(_rawMaterial!),
              onSelected: (item) => setState(
                () => _rawMaterial = OrderLookup(
                  id: item.value,
                  label: item.label,
                ),
              ),
              onCleared: () => setState(() => _rawMaterial = null),
              labelText: l10n.purchaseOrderDetailRawMaterial,
              hintText: l10n.purchaseOrderDetailRawMaterialHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<PurchaseDetailCubit>()
                    .searchUnits(query);
                return items.map(_lookupItem).toList(growable: false);
              },
              selectedItem: _unit == null ? null : _lookupItem(_unit!),
              onSelected: (item) => setState(
                () => _unit = OrderLookup(id: item.value, label: item.label),
              ),
              onCleared: () => setState(() => _unit = null),
              labelText: l10n.purchaseOrderDetailUnit,
              hintText: l10n.purchaseOrderDetailUnitHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.purchaseOrderDetailQuantity,
                hintText: l10n.purchaseOrderDetailQuantityHint,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.purchaseOrderDetailPriceUnit,
                hintText: l10n.purchaseOrderDetailPriceUnitHint,
              ),
            ),
            SizedBox(height: 18.h),
            PernitButton(
              label: l10n.screenSaveAction,
              icon: Icons.save_outlined,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final rawMaterial = _rawMaterial;
    final unit = _unit;
    if (rawMaterial == null ||
        unit == null ||
        _quantityController.text.trim().isEmpty) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final ok = await context.read<PurchaseDetailCubit>().save(
      detailId: widget.detail?.id,
      draft: PurchaseOrderDetailDraft(
        purchaseOrderId: widget.orderId,
        rawMaterialId: rawMaterial.id,
        unitId: unit.id,
        quantity: _quantityController.text,
        priceUnit: _priceController.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }
}

Future<void> _showSalesDetailSheet(
  BuildContext context, {
  required int orderId,
  SalesOrderDetail? detail,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PernitColors.surface,
    builder: (_) => BlocProvider.value(
      value: context.read<SalesDetailCubit>(),
      child: _SalesDetailSheet(orderId: orderId, detail: detail),
    ),
  );
}

class _SalesDetailSheet extends StatefulWidget {
  final int orderId;
  final SalesOrderDetail? detail;

  const _SalesDetailSheet({required this.orderId, this.detail});

  @override
  State<_SalesDetailSheet> createState() => _SalesDetailSheetState();
}

class _SalesDetailSheetState extends State<_SalesDetailSheet> {
  final _quantityController = TextEditingController();
  final _loadedController = TextEditingController();
  final _priceController = TextEditingController();
  OrderLookup? _product;

  @override
  void initState() {
    super.initState();
    final detail = widget.detail;
    if (detail != null) {
      _product = OrderLookup(id: detail.productId, label: detail.productName);
      _quantityController.text = detail.quantity;
      _loadedController.text = detail.loadedQuantity;
      _priceController.text = detail.priceUnit ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _loadedController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.detail != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        12.h,
        16.w,
        16.h + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeader(
              title: isEdit
                  ? l10n.salesOrderDetailEdit
                  : l10n.salesOrderDetailCreate,
            ),
            PernitLookupAutocompleteField<int>(
              fetchItems: (query) async {
                final items = await context
                    .read<SalesDetailCubit>()
                    .searchProducts(query);
                return items.map(_lookupItem).toList(growable: false);
              },
              selectedItem: _product == null ? null : _lookupItem(_product!),
              onSelected: (item) => setState(
                () => _product = OrderLookup(id: item.value, label: item.label),
              ),
              onCleared: () => setState(() => _product = null),
              labelText: l10n.salesOrderDetailProduct,
              hintText: l10n.salesOrderDetailProductHint,
              emptyText: l10n.commonNoResults,
              errorText: l10n.failureUnknown,
              loadingText: l10n.commonLoading,
              retryText: l10n.commonRetry,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _quantityController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.salesOrderDetailQuantity,
                hintText: l10n.salesOrderDetailQuantityHint,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _loadedController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.salesOrderLoadedQuantity,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,6}')),
              ],
              decoration: InputDecoration(
                labelText: l10n.salesOrderDetailPriceUnit,
                hintText: l10n.salesOrderDetailPriceUnitHint,
              ),
            ),
            SizedBox(height: 18.h),
            PernitButton(
              label: l10n.screenSaveAction,
              icon: Icons.save_outlined,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final product = _product;
    if (product == null || _quantityController.text.trim().isEmpty) {
      _showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final ok = await context.read<SalesDetailCubit>().save(
      detailId: widget.detail?.id,
      draft: SalesOrderDetailDraft(
        salesOrderId: widget.orderId,
        productId: product.id,
        quantity: _quantityController.text,
        loadedQuantity: _loadedController.text,
        priceUnit: _priceController.text,
      ),
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _EntityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leading;
  final Widget? badge;
  final List<Widget> trailing;
  final List<Widget> footer;
  final VoidCallback? onTap;

  const _EntityCard({
    required this.title,
    required this.subtitle,
    required this.leading,
    this.badge,
    this.trailing = const [],
    this.footer = const [],
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(leading, color: PernitColors.primary),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: PernitColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (badge != null) ...[
                    SizedBox(width: 8.w),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 136.w),
                          child: badge!,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (trailing.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Wrap(
                    spacing: 4.w,
                    runSpacing: 4.h,
                    children: trailing,
                  ),
                ),
              ],
              if (footer.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Wrap(spacing: 6.w, runSpacing: 6.h, children: footer),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final tone = switch (status) {
      'completed' || 'confirmed' => PernitStatusBadgeTone.success,
      'cancelled' => PernitStatusBadgeTone.danger,
      _ => PernitStatusBadgeTone.pending,
    };
    return PernitStatusBadge(label: status, tone: tone);
  }
}

class _SmallInfo extends StatelessWidget {
  final String text;

  const _SmallInfo(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: PernitColors.background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 36.r, color: PernitColors.textMuted),
          SizedBox(height: 8.h),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String title;

  const _SheetHeader({required this.title});

  @override
  Widget build(BuildContext context) => PernitSheetHeader(title: title);
}

class _ErrorScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;

  const _ErrorScaffold({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              PernitButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PernitLookupItem<int> _lookupItem(OrderLookup item) {
  return PernitLookupItem<int>(
    value: item.id,
    label: item.label,
    subtitle: item.subtitle,
  );
}

DateTime? _parseDate(String value) {
  final text = value.trim();
  if (text.isEmpty) {
    return null;
  }
  return DateTime.tryParse(text);
}

String? _dateText(DateTime? date) {
  if (date == null) {
    return null;
  }
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _purchaseStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'ordered' => l10n.purchaseOrderStatusOrdered,
    'received' => l10n.purchaseOrderStatusReceived,
    'cancelled' => l10n.purchaseOrderStatusCancelled,
    _ => l10n.purchaseOrderStatusDraft,
  };
}

String? _validDropdownValue(String? value, List<String> allowedValues) {
  if (value == null) {
    return null;
  }
  var matches = 0;
  for (final item in allowedValues) {
    if (item == value) {
      matches++;
    }
  }
  return matches == 1 ? value : null;
}

Future<bool> _confirm(BuildContext context, String message) async {
  final l10n = AppLocalizations.of(context)!;
  return showPernitConfirmationDialog(
    context: context,
    title: l10n.commonConfirm,
    message: message,
    cancelLabel: l10n.commonCancel,
    confirmLabel: l10n.commonConfirm,
    danger: true,
  );
}

Future<String?> _promptPurchaseLifecycleReason(
  BuildContext context, {
  required bool closing,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController();
  try {
    return await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          closing ? l10n.purchaseOrderClose : l10n.purchaseOrderReopen,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              closing
                  ? l10n.purchaseOrderCloseConfirm
                  : l10n.purchaseOrderReopenConfirm,
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: controller,
              maxLength: 1000,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: closing
                    ? l10n.purchaseOrderCloseReason
                    : l10n.purchaseOrderReopenReason,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
  } finally {
    controller.dispose();
  }
}

void _showFailure(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  _showText(
    context,
    FailureMessageLocalizer.messageForFailure(l10n, failure),
    tone: PernitFeedbackTone.error,
  );
}

bool _hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

void _showText(
  BuildContext context,
  String message, {
  PernitFeedbackTone tone = PernitFeedbackTone.info,
}) {
  PernitFeedback.show(context, message: message, tone: tone);
}
