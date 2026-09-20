import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('PurchaseDetailCubit', () {
    test('loads details and emits OrderDetailsLoaded', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderDetailsLoaded<PurchaseOrderDetail>>());
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.single.id, 100);
      await cubit.close();
    });

    test('appends items on loadMore', () async {
      final repository = _PurchaseDetailRepository(hasMore: true);
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);
      expect(cubit.state.items, hasLength(1));

      await cubit.loadMore();
      expect(cubit.state.items, hasLength(2));
      await cubit.close();
    });

    test('does not loadMore when hasMore is false', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);
      repository.loadCount = 0;
      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('loadMore is no-op when already loading', () async {
      final repository = _PurchaseDetailRepository(hasMore: true);
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);
      repository.loadCount = 0;
      final first = cubit.loadMore();
      await cubit.loadMore();
      await first;

      expect(repository.loadCount, 1);
      await cubit.close();
    });

    test('loadMore is no-op when orderId is null', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.loadMore();

      expect(repository.loadCount, 0);
      await cubit.close();
    });

    test('emits OrderDetailsFailure on load error', () async {
      final repository = _PurchaseDetailRepository(fail: true);
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderDetailsFailure<PurchaseOrderDetail>>());
      expect(
        (cubit.state as OrderDetailsFailure<PurchaseOrderDetail>).failure!.code,
        FailureCode.server,
      );
      await cubit.close();
    });

    test('creates detail and prepends to list', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );
      final draft = const PurchaseOrderDetailDraft(
        purchaseOrderId: 8,
        rawMaterialId: 3,
        unitId: 1,
        quantity: '10',
      );

      await cubit.load(8);
      final result = await cubit.save(detailId: null, draft: draft);

      expect(result, isTrue);
      expect(cubit.state.items, hasLength(2));
      expect(cubit.state.items.first.id, 200);
      expect(repository.createdDraft, draft);
      await cubit.close();
    });

    test('updates detail in place', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );
      final draft = const PurchaseOrderDetailDraft(
        purchaseOrderId: 8,
        rawMaterialId: 3,
        unitId: 1,
        quantity: '15',
      );

      await cubit.load(8);
      final result = await cubit.save(detailId: 100, draft: draft);

      expect(result, isTrue);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.items.first.quantity, '15.000000');
      expect(repository.updatedId, 100);
      expect(repository.updatedDraft, draft);
      await cubit.close();
    });

    test('deletes detail and removes from list', () async {
      final repository = _PurchaseDetailRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);
      expect(cubit.state.items, hasLength(1));

      final result = await cubit.delete(100);

      expect(result, isTrue);
      expect(cubit.state.items, isEmpty);
      await cubit.close();
    });

    test('save failure returns false and emits OrderDetailsFailure', () async {
      final repository = _PurchaseDetailRepository(saveFail: true);
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );
      final draft = const PurchaseOrderDetailDraft(
        purchaseOrderId: 8,
        rawMaterialId: 3,
        unitId: 1,
        quantity: '10',
      );

      await cubit.load(8);
      final result = await cubit.save(detailId: null, draft: draft);

      expect(result, isFalse);
      expect(cubit.state, isA<OrderDetailsFailure<PurchaseOrderDetail>>());
      await cubit.close();
    });

    test('delete failure returns false and preserves list', () async {
      final repository = _PurchaseDetailRepository(deleteFail: true);
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(repository),
        CreatePurchaseOrderDetailUseCase(repository),
        UpdatePurchaseOrderDetailUseCase(repository),
        DeletePurchaseOrderDetailUseCase(repository),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      await cubit.load(8);
      final result = await cubit.delete(100);

      expect(result, isFalse);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state, isA<OrderDetailsFailure<PurchaseOrderDetail>>());
      await cubit.close();
    });

    test('searchRawMaterials returns materials', () async {
      final lookup = _DetailLookupRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(_PurchaseDetailRepository()),
        CreatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        UpdatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        DeletePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        SearchRawMaterialsUseCase(lookup),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      final result = await cubit.searchRawMaterials('Corn');

      expect(result, hasLength(1));
      expect(result.single.id, 3);
      await cubit.close();
    });

    test('searchRawMaterials returns empty on failure', () async {
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(_PurchaseDetailRepository()),
        CreatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        UpdatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        DeletePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        SearchRawMaterialsUseCase(_DetailLookupRepository(fail: true)),
        SearchUnitsUseCase(_DetailLookupRepository()),
      );

      final result = await cubit.searchRawMaterials('Corn');

      expect(result, isEmpty);
      await cubit.close();
    });

    test('searchUnits returns units', () async {
      final lookup = _DetailLookupRepository();
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(_PurchaseDetailRepository()),
        CreatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        UpdatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        DeletePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(lookup),
      );

      final result = await cubit.searchUnits('kg');

      expect(result, hasLength(1));
      expect(result.single.id, 1);
      await cubit.close();
    });

    test('searchUnits returns empty on failure', () async {
      final cubit = PurchaseDetailCubit(
        LoadPurchaseOrderDetailsUseCase(_PurchaseDetailRepository()),
        CreatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        UpdatePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        DeletePurchaseOrderDetailUseCase(_PurchaseDetailRepository()),
        SearchRawMaterialsUseCase(_DetailLookupRepository()),
        SearchUnitsUseCase(_DetailLookupRepository(fail: true)),
      );

      final result = await cubit.searchUnits('kg');

      expect(result, isEmpty);
      await cubit.close();
    });
  });
}

class _DetailLookupRepository implements OrderLookupRepository {
  final bool fail;
  _DetailLookupRepository({this.fail = false});

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 3, label: 'Yellow Corn')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 1, label: 'kg')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) async =>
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
}

const _purchaseDetail = PurchaseOrderDetail(
  id: 100,
  purchaseOrderId: 8,
  rawMaterialId: 3,
  rawMaterialName: 'Yellow Corn',
  unitId: 1,
  unitName: 'kg',
  quantity: '10.000000',
  receivedQuantity: '0.000000',
  available: '0.000000',
  priceUnit: '5.0000',
  purchaseOrderIsClosed: false,
);

class _PurchaseDetailRepository implements PurchaseRepository {
  PurchaseOrderDetailDraft? createdDraft;
  PurchaseOrderDetailDraft? updatedDraft;
  int? updatedId;
  int loadCount = 0;
  final bool fail;
  final bool hasMore;
  final bool saveFail;
  final bool deleteFail;

  _PurchaseDetailRepository({
    this.fail = false,
    this.hasMore = false,
    this.saveFail = false,
    this.deleteFail = false,
  });

  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) async {
    loadCount++;
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return ApiSuccess(
      OrderPage(
        items: page == 1 ? [_purchaseDetail] : [_updatedDetail],
        page: page,
        totalCount: hasMore ? 2 : 1,
        hasMore: page == 1 && hasMore,
      ),
    );
  }

  @override
  Future<ApiResult<PurchaseOrderDetail>> createDetail(PurchaseOrderDetailDraft draft) async {
    createdDraft = draft;
    if (saveFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'createFailed'));
    return const ApiSuccess(_createdDetail);
  }

  @override
  Future<ApiResult<PurchaseOrderDetail>> updateDetail(int id, PurchaseOrderDetailDraft draft) async {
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
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(PurchaseOrderQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(int id, PurchaseOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) =>
      throw UnimplementedError();
}

const _createdDetail = PurchaseOrderDetail(
  id: 200,
  purchaseOrderId: 8,
  rawMaterialId: 3,
  rawMaterialName: 'Yellow Corn',
  unitId: 1,
  unitName: 'kg',
  quantity: '10.000000',
  receivedQuantity: '0.000000',
  available: '0.000000',
  priceUnit: '5.0000',
  purchaseOrderIsClosed: false,
);

const _updatedDetail = PurchaseOrderDetail(
  id: 100,
  purchaseOrderId: 8,
  rawMaterialId: 3,
  rawMaterialName: 'Yellow Corn',
  unitId: 1,
  unitName: 'kg',
  quantity: '15.000000',
  receivedQuantity: '0.000000',
  available: '0.000000',
  priceUnit: '5.0000',
  purchaseOrderIsClosed: false,
);
