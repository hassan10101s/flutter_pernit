import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/features/orders/domain/orders_domain.dart';
import 'package:flutter_pernit/features/orders/presentation/orders_presentation.dart';

void main() {
  test('purchase list preserves server filters when loading', () async {
    final repository = _PurchaseRepository();
    final cubit = PurchaseListCubit(
      LoadPurchaseOrdersUseCase(repository),
      DeletePurchaseOrderUseCase(repository),
      SearchSuppliersUseCase(_OrderLookupRepository()),
    );

    await cubit.applyFilters(
      const PurchaseOrderQuery(
        status: 'ordered',
        isClosed: false,
        supplierId: 7,
      ),
    );

    expect(repository.lastQuery?.status, 'ordered');
    expect(repository.lastQuery?.isClosed, isFalse);
    expect(repository.lastQuery?.supplierId, 7);
    expect(cubit.state.items.single.id, 8);
    await cubit.close();
  });

  test('purchase lifecycle closes and reopens pessimistically', () async {
    final repository = _PurchaseRepository();
    final cubit = PurchaseLifecycleCubit(
      LoadPurchaseOrderByIdUseCase(repository),
      ClosePurchaseOrderUseCase(repository),
      ReopenPurchaseOrderUseCase(repository),
    );

    await cubit.load(8);
    expect(cubit.state.item?.isClosed, isFalse);
    expect(await cubit.closeOrder(8, reason: 'completed'), isTrue);
    expect(repository.closeReason, 'completed');
    expect(cubit.state.item?.isClosed, isTrue);
    expect(await cubit.reopenOrder(8, reason: 'new shipment'), isTrue);
    expect(repository.reopenReason, 'new shipment');
    expect(cubit.state.item?.isClosed, isFalse);
    await cubit.close();
  });
}

class _OrderLookupRepository implements OrderLookupRepository {
  @override
  Future<ApiResult<List<OrderLookup>>> searchSuppliers({
    String? search,
  }) async => const ApiSuccess([OrderLookup(id: 7, label: 'Delta Supply')]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchCustomers({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchRawMaterials({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchProducts({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchWarehouses({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchFormulas({String? search}) async =>
      const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchReceivedRawMaterials({
    String? search,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<OrderLookup>>> searchUnits({String? search}) async =>
      const ApiSuccess([]);
}

class _PurchaseRepository implements PurchaseRepository {
  PurchaseOrderQuery? lastQuery;
  String? closeReason;
  String? reopenReason;

  @override
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  ) async {
    lastQuery = query;
    return const ApiSuccess(
      OrderPage(items: [_openOrder], totalCount: 1, page: 1, hasMore: false),
    );
  }

  @override
  Future<ApiResult<PurchaseOrder>> loadOrder(int id) async {
    return const ApiSuccess(_openOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason}) async {
    closeReason = reason;
    return ApiSuccess(_order(isClosed: true, closeReason: reason));
  }

  @override
  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason}) async {
    reopenReason = reason;
    return const ApiSuccess(_openOrder);
  }

  @override
  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  ) => throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) async => const ApiSuccess(true);

  @override
  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrderDetail>> createDetail(
    PurchaseOrderDetailDraft draft,
  ) => throw UnimplementedError();

  @override
  Future<ApiResult<PurchaseOrderDetail>> updateDetail(
    int id,
    PurchaseOrderDetailDraft draft,
  ) => throw UnimplementedError();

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
