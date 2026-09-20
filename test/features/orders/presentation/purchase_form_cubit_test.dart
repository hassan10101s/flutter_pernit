import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('PurchaseFormCubit', () {
    test('loads existing order and emits OrderFormReady', () async {
      final repository = _PurchaseFormRepository();
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_FormLookupRepository()),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderFormReady<PurchaseOrder>>());
      expect(cubit.state.item?.id, 8);
      await cubit.close();
    });

    test('emits OrderFormFailure on load error', () async {
      final repository = _PurchaseFormRepository(fail: true);
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_FormLookupRepository()),
      );

      await cubit.load(8);

      expect(cubit.state, isA<OrderFormFailure<PurchaseOrder>>());
      await cubit.close();
    });

    test('creates new order and emits OrderFormSuccess', () async {
      final repository = _PurchaseFormRepository();
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_FormLookupRepository()),
      );
      final draft = const PurchaseOrderDraft(supplierId: 7, status: 'draft');

      await cubit.submit(id: null, draft: draft);

      expect(cubit.state, isA<OrderFormSuccess<PurchaseOrder>>());
      expect(cubit.state.item?.id, 8);
      expect(repository.createdDraft, draft);
      await cubit.close();
    });

    test('updates existing order and emits OrderFormSuccess', () async {
      final repository = _PurchaseFormRepository();
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_FormLookupRepository()),
      );
      final draft = const PurchaseOrderDraft(supplierId: 7, status: 'ordered');

      await cubit.submit(id: 8, draft: draft);

      expect(cubit.state, isA<OrderFormSuccess<PurchaseOrder>>());
      expect(repository.updatedId, 8);
      expect(repository.updatedDraft, draft);
      await cubit.close();
    });

    test('emits OrderFormFailure on submit error', () async {
      final repository = _PurchaseFormRepository(submitFail: true);
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(repository),
        CreatePurchaseOrderUseCase(repository),
        UpdatePurchaseOrderUseCase(repository),
        SearchSuppliersUseCase(_FormLookupRepository()),
      );
      final draft = const PurchaseOrderDraft(supplierId: 7, status: 'draft');

      await cubit.submit(id: null, draft: draft);

      expect(cubit.state, isA<OrderFormFailure<PurchaseOrder>>());
      expect((cubit.state as OrderFormFailure<PurchaseOrder>).failure!.code,
          FailureCode.server);
      await cubit.close();
    });

    test('searchSuppliers returns suppliers', () async {
      final lookup = _FormLookupRepository();
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(_PurchaseFormRepository()),
        CreatePurchaseOrderUseCase(_PurchaseFormRepository()),
        UpdatePurchaseOrderUseCase(_PurchaseFormRepository()),
        SearchSuppliersUseCase(lookup),
      );

      final result = await cubit.searchSuppliers('Delta');

      expect(result, hasLength(1));
      expect(result.single.id, 7);
      await cubit.close();
    });

    test('searchSuppliers returns empty on failure', () async {
      final cubit = PurchaseFormCubit(
        LoadPurchaseOrderByIdUseCase(_PurchaseFormRepository()),
        CreatePurchaseOrderUseCase(_PurchaseFormRepository()),
        UpdatePurchaseOrderUseCase(_PurchaseFormRepository()),
        SearchSuppliersUseCase(_FormLookupRepository(fail: true)),
      );

      final result = await cubit.searchSuppliers('Delta');

      expect(result, isEmpty);
      await cubit.close();
    });
  });
}

class _FormLookupRepository implements OrderLookupRepository {
  final bool fail;
  _FormLookupRepository({this.fail = false});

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

const _purchaseFormOrder = PurchaseOrder(
  id: 8,
  supplierId: 7,
  supplierName: 'Delta Supply',
  status: 'draft',
  totalAmount: '0.0000',
  totalQuantity: '0.000000',
  isClosed: false,
  createdByUsername: 'xx',
);

class _PurchaseFormRepository implements PurchaseRepository {
  PurchaseOrderDraft? createdDraft;
  PurchaseOrderDraft? updatedDraft;
  int? updatedId;
  final bool fail;
  final bool submitFail;

  _PurchaseFormRepository({this.fail = false, this.submitFail = false});

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess(_purchaseFormOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) async {
    createdDraft = draft;
    if (submitFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'createFailed'));
    return const ApiSuccess(_purchaseFormOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(int id, PurchaseOrderDraft draft) async {
    updatedId = id;
    updatedDraft = draft;
    if (submitFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'updateFailed'));
    return const ApiSuccess(_purchaseFormOrder);
  }

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(PurchaseOrderQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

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

  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) =>
      throw UnimplementedError();
}
