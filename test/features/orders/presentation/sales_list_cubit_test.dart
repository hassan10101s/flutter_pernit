import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('SalesListCubit', () {
    test('loads orders and emits OrdersListLoaded', () async {
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListLoaded<SalesOrder>>());
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.id, 15);
      expect(cubit.state.items.single.status, 'open');
      await cubit.close();
    });

    test('forwards search and status parameters', () async {
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load(search: 'P-100', status: 'loaded');

      expect(repository.lastQuery?.search, 'P-100');
      expect(repository.lastQuery?.status, 'loaded');
      await cubit.setSearch('  عميل  ');
      await cubit.refresh();
      expect(repository.lastQuery?.search, 'عميل');
      expect(repository.lastQuery?.status, 'loaded');
      await cubit.load(search: '', status: null);
      expect(repository.lastQuery?.search, isNull);
      expect(repository.lastQuery?.status, isNull);
      await cubit.close();
    });

    test('emits empty state when server returns no orders', () async {
      final repository = _SalesRepository(empty: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListLoaded<SalesOrder>>());
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('emits OrdersListFailure on server error', () async {
      final repository = _SalesRepository(fail: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();

      expect(cubit.state, isA<OrdersListFailure<SalesOrder>>());
      expect(
        (cubit.state as OrdersListFailure<SalesOrder>).failure!.code,
        FailureCode.server,
      );
      await cubit.close();
    });

    test('appends items on loadMore', () async {
      final repository = _SalesRepository(hasMore: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));

      await cubit.loadMore();
      expect(cubit.state.items, hasLength(2));
      await cubit.close();
    });

    test('does not loadMore when hasMore is false', () async {
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();
      repository.loadCount = 0;
      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('ignores an older page when the search changes', () async {
      final repository = _SalesRepository(hasMore: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );
      await cubit.load();
      final next = cubit.loadMore();
      await cubit.setSearch('new');
      await next;
      expect(cubit.state.page, 1);
      expect(cubit.state.items, hasLength(1));
      await cubit.close();
    });

    test('does not loadMore while already loading', () async {
      final repository = _SalesRepository(hasMore: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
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
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(15);

      expect(result, isTrue);
      expect(cubit.state.items, isEmpty);
      expect(cubit.state, isA<OrdersListLoaded<SalesOrder>>());
      await cubit.close();
    });

    test('delete preserves item and returns false on failure', () async {
      final repository = _SalesRepository(deleteFail: true);
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load();
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(15);

      expect(result, isFalse);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state, isA<OrdersListFailure<SalesOrder>>());
      await cubit.close();
    });

    test('race condition: stale request is ignored', () async {
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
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

    test('load without arguments clears previous search and status', () async {
      final repository = _SalesRepository();
      final cubit = SalesListCubit(
        LoadSalesOrdersUseCase(repository),
        DeleteSalesOrderUseCase(repository),
      );

      await cubit.load(search: 'P-100', status: 'loaded');
      expect(repository.lastQuery?.search, 'P-100');
      expect(repository.lastQuery?.status, 'loaded');

      repository.lastQuery = null;
      await cubit.load();

      expect(repository.lastQuery?.search, isNull);
      expect(repository.lastQuery?.status, isNull);
      await cubit.close();
    });
  });
}

const _salesOrder = SalesOrder(
  id: 15,
  orderNo: 'SO-001',
  customerId: 3,
  customerName: 'Acme Corp',
  warehouseSourceId: 1,
  status: 'open',
);

class _SalesRepository implements SalesRepository {
  SalesOrderQuery? lastQuery;
  int loadCount = 0;
  bool holdResponse = false;
  bool returnEmpty = false;
  final bool empty;
  final bool fail;
  final bool hasMore;
  final bool deleteFail;

  _SalesRepository({
    this.empty = false,
    this.fail = false,
    this.hasMore = false,
    this.deleteFail = false,
  });

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(
    SalesOrderQuery query,
  ) async {
    loadCount++;
    lastQuery = query;
    if (holdResponse) {
      return const ApiSuccess(
        OrderPage(items: [], page: 1, totalCount: 0, hasMore: false),
      );
    }
    if (returnEmpty) {
      return const ApiSuccess(
        OrderPage(items: [], page: 1, totalCount: 0, hasMore: false),
      );
    }
    if (fail) {
      return const ApiFailure(
        Failure(code: FailureCode.server, messageKey: 'serverError'),
      );
    }
    if (empty) {
      return const ApiSuccess(
        OrderPage(items: [], page: 1, totalCount: 0, hasMore: false),
      );
    }
    return ApiSuccess(
      OrderPage(
        items: [_salesOrder],
        page: query.page,
        totalCount: hasMore ? 2 : 1,
        hasMore: query.page == 1 && hasMore,
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<SalesOrder>> updateOrder(
    int id,
    SalesOrderDraft draft,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async {
    if (deleteFail) {
      return const ApiFailure(
        Failure(code: FailureCode.server, messageKey: 'deleteFailed'),
      );
    }
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<SalesOrderDetail>> createDetail(
    SalesOrderDetailDraft draft,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(
    int id,
    SalesOrderDetailDraft draft,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<bool>> deleteDetail(int id) async {
    throw UnimplementedError();
  }

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) async {
    throw UnimplementedError();
  }
}
