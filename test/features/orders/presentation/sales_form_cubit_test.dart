import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  group('SalesFormCubit', () {
    test('loads existing order and emits OrderFormReady', () async {
      final repository = _SalesFormRepository();
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(repository),
        CreateSalesOrderUseCase(repository),
        UpdateSalesOrderUseCase(repository),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderFormReady<SalesOrder>>());
      expect(cubit.state.item?.id, 15);
      await cubit.close();
    });

    test('emits OrderFormFailure on load error', () async {
      final repository = _SalesFormRepository(fail: true);
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(repository),
        CreateSalesOrderUseCase(repository),
        UpdateSalesOrderUseCase(repository),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );

      await cubit.load(15);

      expect(cubit.state, isA<OrderFormFailure<SalesOrder>>());
      await cubit.close();
    });

    test('creates new order and emits OrderFormSuccess', () async {
      final repository = _SalesFormRepository();
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(repository),
        CreateSalesOrderUseCase(repository),
        UpdateSalesOrderUseCase(repository),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );
      final draft = const SalesOrderDraft(
        orderNo: 'SO-002',
        customerId: 3,
        warehouseSourceId: 1,
        status: 'draft',
      );

      await cubit.submit(id: null, draft: draft);

      expect(cubit.state, isA<OrderFormSuccess<SalesOrder>>());
      expect(cubit.state.item?.id, 15);
      expect(repository.createdDraft, draft);
      await cubit.close();
    });

    test('updates existing order and emits OrderFormSuccess', () async {
      final repository = _SalesFormRepository();
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(repository),
        CreateSalesOrderUseCase(repository),
        UpdateSalesOrderUseCase(repository),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );
      final draft = const SalesOrderDraft(
        orderNo: 'SO-001',
        customerId: 3,
        warehouseSourceId: 1,
        status: 'loaded',
      );

      await cubit.submit(id: 15, draft: draft);

      expect(cubit.state, isA<OrderFormSuccess<SalesOrder>>());
      expect(repository.updatedId, 15);
      expect(repository.updatedDraft, draft);
      await cubit.close();
    });

    test('emits OrderFormFailure on submit error', () async {
      final repository = _SalesFormRepository(submitFail: true);
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(repository),
        CreateSalesOrderUseCase(repository),
        UpdateSalesOrderUseCase(repository),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );
      final draft = const SalesOrderDraft(
        orderNo: 'SO-002',
        customerId: 3,
        warehouseSourceId: 1,
        status: 'draft',
      );

      await cubit.submit(id: null, draft: draft);

      expect(cubit.state, isA<OrderFormFailure<SalesOrder>>());
      expect((cubit.state as OrderFormFailure<SalesOrder>).failure!.code,
          FailureCode.server);
      await cubit.close();
    });

    test('searchCustomers returns customers', () async {
      final lookup = _FormLookupRepository();
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(_SalesFormRepository()),
        CreateSalesOrderUseCase(_SalesFormRepository()),
        UpdateSalesOrderUseCase(_SalesFormRepository()),
        SearchCustomersUseCase(lookup),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );

      final result = await cubit.searchCustomers('Acme');

      expect(result, hasLength(1));
      expect(result.single.id, 3);
      await cubit.close();
    });

    test('searchCustomers returns empty on failure', () async {
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(_SalesFormRepository()),
        CreateSalesOrderUseCase(_SalesFormRepository()),
        UpdateSalesOrderUseCase(_SalesFormRepository()),
        SearchCustomersUseCase(_FormLookupRepository(fail: true)),
        SearchWarehousesUseCase(_FormLookupRepository()),
      );

      final result = await cubit.searchCustomers('Acme');

      expect(result, isEmpty);
      await cubit.close();
    });

    test('searchWarehouses returns warehouses', () async {
      final lookup = _FormLookupRepository();
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(_SalesFormRepository()),
        CreateSalesOrderUseCase(_SalesFormRepository()),
        UpdateSalesOrderUseCase(_SalesFormRepository()),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(lookup),
      );

      final result = await cubit.searchWarehouses('Main');

      expect(result, hasLength(1));
      expect(result.single.id, 1);
      await cubit.close();
    });

    test('searchWarehouses returns empty on failure', () async {
      final cubit = SalesFormCubit(
        LoadSalesOrderByIdUseCase(_SalesFormRepository()),
        CreateSalesOrderUseCase(_SalesFormRepository()),
        UpdateSalesOrderUseCase(_SalesFormRepository()),
        SearchCustomersUseCase(_FormLookupRepository()),
        SearchWarehousesUseCase(_FormLookupRepository(fail: true)),
      );

      final result = await cubit.searchWarehouses('Main');

      expect(result, isEmpty);
      await cubit.close();
    });
  });
}

class _FormLookupRepository implements OrderLookupRepository {
  final bool fail;
  _FormLookupRepository({this.fail = false});

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 3, label: 'Acme Corp')]);
  }

  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({String? search}) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess([OrderLookup(id: 1, label: 'Main Warehouse')]);
  }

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

const _salesFormOrder = SalesOrder(
  id: 15,
  orderNo: 'SO-001',
  customerId: 3,
  customerName: 'Acme Corp',
  warehouseSourceId: 1,
  warehouseSourceName: 'Main Warehouse',
  status: 'draft',
);

class _SalesFormRepository implements SalesRepository {
  SalesOrderDraft? createdDraft;
  SalesOrderDraft? updatedDraft;
  int? updatedId;
  final bool fail;
  final bool submitFail;

  _SalesFormRepository({this.fail = false, this.submitFail = false});

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) async {
    if (fail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'serverError'));
    return const ApiSuccess(_salesFormOrder);
  }

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) async {
    createdDraft = draft;
    if (submitFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'createFailed'));
    return const ApiSuccess(_salesFormOrder);
  }

  @override
  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft) async {
    updatedId = id;
    updatedDraft = draft;
    if (submitFail) return const ApiFailure(Failure(code: FailureCode.server, messageKey: 'updateFailed'));
    return const ApiSuccess(_salesFormOrder);
  }

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(SalesOrderQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> createDetail(SalesOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(int id, SalesOrderDetailDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteDetail(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) =>
      throw UnimplementedError();
}
