import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('PurchaseListCubit', () {
    test('loads orders and emits OrdersListLoaded', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListLoaded<PurchaseOrder>>());
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.id, 8);
      await cubit.close();
    });

    test('preserves server filters when loading via applyFilters', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.applyFilters(
        const PurchaseOrderQuery(status: 'ordered', isClosed: false, supplierId: 7),
      );

      expect(repository.lastQuery?.status, 'ordered');
      expect(repository.lastQuery?.isClosed, isFalse);
      expect(repository.lastQuery?.supplierId, 7);
      expect(cubit.state.items.single.id, 8);
      await cubit.close();
    });

    test('emits empty state when server returns no orders', () async {
      final repository = _PurchaseRepository(empty: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListLoaded<PurchaseOrder>>());
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('emits OrdersListFailure on server error', () async {
      final repository = _PurchaseRepository(fail: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListFailure<PurchaseOrder>>());
      expect((cubit.state as OrdersListFailure<PurchaseOrder>).failure!.code,
          FailureCode.server);
      await cubit.close();
    });

    test('appends items on loadMore', () async {
      final repository = _PurchaseRepository(hasMore: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.hasMore, isFalse);
      await cubit.close();
    });

    test('does not loadMore when hasMore is false', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      repository.loadCount = 0;
      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('does not loadMore while already loading', () async {
      final repository = _PurchaseRepository(hasMore: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      repository.loadCount = 0;
      final first = cubit.loadMore();
      await cubit.loadMore();
      await first;

      expect(repository.loadCount, 1);
      await cubit.close();
    });

    test('delete removes item and returns true on success', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(8);
      expect(result, isTrue);
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('delete preserves item and returns false on failure', () async {
      final repository = _PurchaseRepository(deleteFail: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(8);
      expect(result, isFalse);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state, isA<OrdersListFailure<PurchaseOrder>>());
      await cubit.close();
    });

    test('setSearch sends trimmed search to server', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.setSearch('  corn  ');

      expect(repository.lastQuery?.search, 'corn');
      await cubit.close();
    });

    test('setSearch with empty string clears search', () async {
      final repository = _PurchaseRepository(hasMore: false);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      await cubit.setSearch('');

      expect(repository.lastQuery?.search, isNull);
      await cubit.close();
    });

    test('setStatus updates query status filter', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.setStatus('received');

      expect(repository.lastQuery?.status, 'received');
      await cubit.close();
    });

    test('setClosed toggles isClosed filter', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.setClosed(true);

      expect(repository.lastQuery?.isClosed, isTrue);
      await cubit.close();
    });

    test('race condition: stale request is ignored', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      repository.holdResponse = true;
      final firstLoad = cubit.load();

      repository.holdResponse = false;
      repository.returnEmpty = true;
      await cubit.load();
      await firstLoad;

      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('searchSuppliers delegates to lookup repository', () async {
      final lookup = _OrderLookupRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(_PurchaseRepository()),
        DeletePurchaseOrderUseCase(_PurchaseRepository()),
        SearchSuppliersUseCase(lookup),
      );

      final result = await cubit.searchSuppliers('Delta');
      expect(result, hasLength(1));
      expect(result.single.id, 7);
      await cubit.close();
    });

    test('queries orders with page 1 on every load', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(repository),
        DeletePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_OrderLookupRepository()),
      );

      await cubit.load();
      expect(repository.lastQuery?.page, 1);

      await cubit.load();
      expect(repository.lastQuery?.page, 1);
      await cubit.close();
    });

    test('searchSuppliers returns empty list on failure', () async {
      final lookup = _OrderLookupRepository(fail: true);
      final cubit = PurchaseListCubit(
        LoadPurchaseOrdersUseCase(_PurchaseRepository()),
        DeletePurchaseOrderUseCase(_PurchaseRepository()),
        SearchSuppliersUseCase(lookup),
      );

      final result = await cubit.searchSuppliers('Delta');
      expect(result, isEmpty);
      await cubit.close();
    });
  });

  group('PurchaseLifecycleCubit', () {
    test('loads order and emits OrderActionReady', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderActionReady<PurchaseOrder>>());
      expect(cubit.state.item?.isClosed, isFalse);
      await cubit.close();
    });

    test('emits OrderActionFailure on load error', () async {
      final repository = _PurchaseRepository(fail: true);
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderActionFailure<PurchaseOrder>>());
      await cubit.close();
    });

    test('closes and reopens pessimistically', () async {
      final repository = _PurchaseRepository();
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      );

      await cubit.load(8);
      expect(cubit.state.item?.isClosed, isFalse);

      final closeResult = await cubit.closeOrder(8, reason: 'completed');

      expect(closeResult, isTrue);
      expect(repository.closeReason, 'completed');
      expect(cubit.state.item?.isClosed, isTrue);

      final reopenResult = await cubit.reopenOrder(8, reason: 'new shipment');

      expect(reopenResult, isTrue);
      expect(repository.reopenReason, 'new shipment');
      expect(cubit.state.item?.isClosed, isFalse);
      await cubit.close();
    });

    test('close failure returns false and preserves original item', () async {
      final repository = _PurchaseRepository(closeFail: true);
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      );

      await cubit.load(8);
      final result = await cubit.closeOrder(8, reason: 'completed');

      expect(result, isFalse);
      expect(cubit.state, isA<OrderActionFailure<PurchaseOrder>>());
      expect(cubit.state.item?.isClosed, isFalse);
      await cubit.close();
    });

    test('reopen failure returns false and preserves original item', () async {
      final repository = _PurchaseRepository(reopenFail: true);
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        ClosePurchaseOrderUseCase(repository),
        ReopenPurchaseOrderUseCase(repository),
      );

      await cubit.load(8);
      await cubit.closeOrder(8);
      expect(cubit.state.item?.isClosed, isTrue);

      final result = await cubit.reopenOrder(8, reason: 'stock arrived');

      expect(result, isFalse);
      expect(cubit.state, isA<OrderActionFailure<PurchaseOrder>>());
      expect(cubit.state.item?.isClosed, isTrue);
      await cubit.close();
    });

    test('closeOrder returns false when no item is loaded', () async {
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(_PurchaseRepository()),
        ClosePurchaseOrderUseCase(_PurchaseRepository()),
        ReopenPurchaseOrderUseCase(_PurchaseRepository()),
      );

      final result = await cubit.closeOrder(8);

      expect(result, isFalse);
      await cubit.close();
    });

    test('reopenOrder returns false when no item is loaded', () async {
      final cubit = PurchaseLifecycleCubit(
        LoadPurchaseOrderByIdUseCase(_PurchaseRepository()),
        ClosePurchaseOrderUseCase(_PurchaseRepository()),
        ReopenPurchaseOrderUseCase(_PurchaseRepository()),
      );

      final result = await cubit.reopenOrder(8);

      expect(result, isFalse);
      await cubit.close();
    });
  });
}

class _OrderLookupRepository implements OrderLookupRepository {
  final bool fail;
  _OrderLookupRepository({this.fail = false});

  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 7, label: 'Delta Supply')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) async =>
      const ApiSuccess([]);
}

class _PurchaseRepository implements PurchaseRepository {
  PurchaseOrderQuery? lastQuery;
  String? closeReason;
  String? reopenReason;
  int loadCount = 0;
  bool holdResponse = false;
  bool returnEmpty = false;
  final bool empty;
  final bool fail;
  final bool hasMore;
  final bool deleteFail;
  final bool closeFail;
  final bool reopenFail;

  _PurchaseRepository({
    this.empty = false,
    this.fail = false,
    this.hasMore = false,
    this.deleteFail = false,
    this.closeFail = false,
    this.reopenFail = false,
  });

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(PurchaseOrderQuery query) async {
    loadCount++;
    lastQuery = query;
    if (holdResponse) return const ApiSuccess(OrderPage(items: [], page: 1, totalCount: 0, hasMore: false));
    if (returnEmpty) return const ApiSuccess(OrderPage(items: [], page: 1, totalCount: 0, hasMore: false));
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    if (empty) return const ApiSuccess(OrderPage(items: [], page: 1, totalCount: 0, hasMore: false));
    return ApiSuccess(
      OrderPage(
        items: hasMore ? [_openOrder] : [_openOrder],
        page: query.page,
        totalCount: hasMore ? 2 : 1,
        hasMore: query.page == 1 && hasMore,
      ),
    );
  }

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess(_openOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) async {
    closeReason = reason;
    if (closeFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'closeFailed'));
    return ApiSuccess(_order(isClosed: true, closeReason: reason));
  }

  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) async {
    reopenReason = reason;
    if (reopenFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'reopenFailed'));
    return const ApiSuccess(_openOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(int id, PurchaseOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async {
    if (deleteFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'deleteFailed'));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrderDetail>> createDetail(PurchaseOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrderDetail>> updateDetail(int id, PurchaseOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteDetail(int id) => throw UnimplementedError();
}

const _openOrder = PurchaseOrder(
  id: 8,
  supplierId: 7,
  supplierName: 'Delta Supply',
  status: 'ordered',
  totalAmount: '1250.0000',
  totalQuantity: '10.000000',
  isClosed: false,
  createdByUsername: 'xx',
);

PurchaseOrder _order({required bool isClosed, String? closeReason}) {
  return PurchaseOrder(
    id: _openOrder.id,
    supplierId: _openOrder.supplierId,
    supplierName: _openOrder.supplierName,
    status: _openOrder.status,
    totalAmount: _openOrder.totalAmount,
    totalQuantity: _openOrder.totalQuantity,
    isClosed: isClosed,
    closeReason: closeReason,
    createdByUsername: _openOrder.createdByUsername,
  );
}
