import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('SalesDetailCubit', () {
    test('loads details and emits OrderDetailsLoaded', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderDetailsLoaded<SalesOrderDetail>>());
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.id, 50);
      await cubit.close();
    });

    test('appends items on loadMore', () async {
      final repository = _SalesDetailRepository(hasMore: true);
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);
      expect(cubit.state.items, hasLength(1));

      await cubit.loadMore();
      expect(cubit.state.items, hasLength(2));
      await cubit.close();
    });

    test('does not loadMore when hasMore is false', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);
      repository.loadCount = 0;
      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('loadMore is no-op when already loading', () async {
      final repository = _SalesDetailRepository(hasMore: true);
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);
      repository.loadCount = 0;
      final first = cubit.loadMore();
      await cubit.loadMore();
      await first;

      expect(repository.loadCount, 1);
      await cubit.close();
    });

    test('loadMore is no-op when orderId is null', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('emits OrderDetailsFailure on load error', () async {
      final repository = _SalesDetailRepository(fail: true);
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderDetailsFailure<SalesOrderDetail>>());
      expect(
        (cubit.state as OrderDetailsFailure<SalesOrderDetail>).failure!.code,
        FailureCode.server,
      );
      await cubit.close();
    });

    test('creates detail and prepends to list', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );
      final draft = const SalesOrderDetailDraft(
        salesOrderId: 15,
        productId: 5,
        quantity: '20',
      );

      await cubit.load(15);
      final result = await cubit.save(detailId: null, draft: draft);

      expect(result, isTrue);
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.items.first.id, 60);
      expect(repository.createdDraft, draft);
      await cubit.close();
    });

    test('updates detail in place', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );
      final draft = const SalesOrderDetailDraft(
        salesOrderId: 15,
        productId: 5,
        quantity: '25',
      );

      await cubit.load(15);
      final result = await cubit.save(detailId: 50, draft: draft);

      expect(result, isTrue);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.first.quantity, '25.0000');
      expect(repository.updatedId, 50);
      expect(repository.updatedDraft, draft);
      await cubit.close();
    });

    test('deletes detail and removes from list', () async {
      final repository = _SalesDetailRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(50);

      expect(result, isTrue);
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('save failure returns false and emits OrderDetailsFailure', () async {
      final repository = _SalesDetailRepository(saveFail: true);
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );
      final draft = const SalesOrderDetailDraft(
        salesOrderId: 15,
        productId: 5,
        quantity: '20',
      );

      await cubit.load(15);
      final result = await cubit.save(detailId: null, draft: draft);

      expect(result, isFalse);
      expect(cubit.state, isA<OrderDetailsFailure<SalesOrderDetail>>());
      await cubit.close();
    });

    test('delete failure returns false and preserves list', () async {
      final repository = _SalesDetailRepository(deleteFail: true);
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(repository),
        CreateSalesOrderDetailUseCase(repository),
        UpdateSalesOrderDetailUseCase(repository),
        DeleteSalesOrderDetailUseCase(repository),
        SearchProductsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(15);
      final result = await cubit.delete(50);

      expect(result, isFalse);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state, isA<OrderDetailsFailure<SalesOrderDetail>>());
      await cubit.close();
    });

    test('searchProducts returns products', () async {
      final lookup = _DetailLookupRepository();
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(_SalesDetailRepository()),
        CreateSalesOrderDetailUseCase(_SalesDetailRepository()),
        UpdateSalesOrderDetailUseCase(_SalesDetailRepository()),
        DeleteSalesOrderDetailUseCase(_SalesDetailRepository()),
        SearchProductsUseCase(lookup),
      );

      final result = await cubit.searchProducts('Widget');

      expect(result, hasLength(1));
      expect(result.single.id, 5);
      await cubit.close();
    });

    test('searchProducts returns empty on failure', () async {
      final cubit = SalesDetailCubit(
        LoadSalesOrderDetailsUseCase(_SalesDetailRepository()),
        CreateSalesOrderDetailUseCase(_SalesDetailRepository()),
        UpdateSalesOrderDetailUseCase(_SalesDetailRepository()),
        DeleteSalesOrderDetailUseCase(_SalesDetailRepository()),
        SearchProductsUseCase(_DetailLookupRepository(fail: true)),
      );

      final result = await cubit.searchProducts('Widget');

      expect(result, isEmpty);
      await cubit.close();
    });
  });
}

class _DetailLookupRepository implements OrderLookupRepository {
  final bool fail;
  _DetailLookupRepository({this.fail = false});

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 5, label: 'Widget A')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search}) async =>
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

const _salesDetail = SalesOrderDetail(
  id: 50,
  salesOrderId: 15,
  productId: 5,
  productName: 'Widget A',
  quantity: '20.0000',
  loadedQuantity: '0.0000',
  priceUnit: '50.0000',
);

class _SalesDetailRepository implements SalesRepository {
  SalesOrderDetailDraft? createdDraft;
  SalesOrderDetailDraft? updatedDraft;
  int? updatedId;
  int loadCount = 0;
  final bool fail;
  final bool hasMore;
  final bool saveFail;
  final bool deleteFail;

  _SalesDetailRepository({
    this.fail = false,
    this.hasMore = false,
    this.saveFail = false,
    this.deleteFail = false,
  });

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    loadCount++;
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return ApiSuccess(
      OrderPage(
        items: page == 1 ? [_salesDetail] : [_updatedDetail],
        page: page,
        totalCount: hasMore ? 2 : 1,
        hasMore: page == 1 && hasMore,
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrderDetail>> createDetail(SalesOrderDetailDraft draft) async {
    createdDraft = draft;
    if (saveFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'createFailed'));
    return const ApiSuccess(_createdDetail);
  }

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(int id, SalesOrderDetailDraft draft) async {
    updatedId = id;
    updatedDraft = draft;
    if (saveFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'updateFailed'));
    return const ApiSuccess(_updatedDetail);
  }

  @override
  Future<ApiResult<bool>> deleteDetail(int id) async {
    if (deleteFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'deleteFailed'));
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(SalesOrderQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) =>
      throw UnimplementedError();
}

const _createdDetail = SalesOrderDetail(
  id: 60,
  salesOrderId: 15,
  productId: 5,
  productName: 'Widget A',
  quantity: '20.0000',
  loadedQuantity: '0.0000',
  priceUnit: '50.0000',
);

const _updatedDetail = SalesOrderDetail(
  id: 50,
  salesOrderId: 15,
  productId: 5,
  productName: 'Widget A',
  quantity: '25.0000',
  loadedQuantity: '0.0000',
  priceUnit: '50.0000',
);
