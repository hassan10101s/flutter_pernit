import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/features/orders/domain/entities/order_page.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order_detail.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order_detail_draft.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order_draft.dart';
import 'package:flutter_pernit/features/orders/domain/entities/sales_order_query.dart';
import 'package:flutter_pernit/features/orders/domain/repos/sales_repository.dart';
import 'package:flutter_pernit/features/orders/domain/usecases/load_sales_orders_use_case.dart';

void main() {
  group('LoadSalesOrdersUseCase', () {
    test('loads sales orders from repository', () async {
      final repository = _SalesRepository();
      final useCase = LoadSalesOrdersUseCase(repository);

      final result = await useCase(const SalesOrderQuery(page: 1));

      expect(result, isA<ApiSuccess<OrderPage<SalesOrder>>>());
      final page = (result as ApiSuccess<OrderPage<SalesOrder>>).data;
      expect(page.items, hasLength(1));
      expect(page.items.first.id, 15);
      expect(page.items.first.status, 'open');
      expect(repository.lastQuery?.page, 1);
    });

    test('forwards search parameter', () async {
      final repository = _SalesRepository();
      final useCase = LoadSalesOrdersUseCase(repository);

      await useCase(const SalesOrderQuery(search: 'P-100', status: 'loaded'));

      expect(repository.lastQuery?.search, 'P-100');
      expect(repository.lastQuery?.status, 'loaded');
    });
  });
}

class _SalesRepository implements SalesRepository {
  SalesOrderQuery? lastQuery;

  @override
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(
    SalesOrderQuery query,
  ) async {
    lastQuery = query;
    return ApiSuccess(
      OrderPage(
        items: [
          const SalesOrder(
            id: 15,
            orderNo: 'SO-001',
            customerId: 3,
            customerName: 'Acme Corp',
            warehouseSourceId: 1,
            status: 'open',
          ),
        ],
        page: query.page,
        totalCount: 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<SalesOrder>> loadOrder(int id) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  }) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> createDetail(
    SalesOrderDetailDraft draft,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrderDetail>> updateDetail(
    int id,
    SalesOrderDetailDraft draft,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteDetail(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<SalesOrder>> updateStatus(int id, String status) =>
      throw UnimplementedError();
}
