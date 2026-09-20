import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_lookup.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_material.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_material_draft.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_order.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_order_draft.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_order_query.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_page.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_order_repository.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_production_orders_usecase.dart';
import 'package:flutter_pernit/features/production/domain/usecases/reserve_materials_usecase.dart';

void main() {
  group('LoadProductionOrdersUseCase', () {
    test('loads production orders from repository', () async {
      final repository = _ProductionOrderRepository();
      final useCase = LoadProductionOrdersUseCase(repository);

      final result = await useCase(const ProductionOrderQuery(page: 1));

      expect(result, isA<ApiSuccess<ProductionPage<ProductionOrder>>>());
      final page = (result as ApiSuccess<ProductionPage<ProductionOrder>>).data;
      expect(page.items, hasLength(1));
      expect(page.items.first.id, 42);
      expect(page.items.first.status, 'in_progress');
      expect(repository.lastQuery?.page, 1);
    });

    test('forwards empty results', () async {
      final repository = _ProductionOrderRepository(empty: true);
      final useCase = LoadProductionOrdersUseCase(repository);

      final result = await useCase(const ProductionOrderQuery(page: 1));

      expect(result, isA<ApiSuccess<ProductionPage<ProductionOrder>>>());
      final page = (result as ApiSuccess<ProductionPage<ProductionOrder>>).data;
      expect(page.items, isEmpty);
    });
  });

  group('ReserveMaterialsUseCase', () {
    test('reserves materials and returns updated order', () async {
      final repository = _ProductionOrderRepository();
      final useCase = ReserveMaterialsUseCase(repository);
      const order = ProductionOrder(
        id: 42,
        orderNo: 'PO-001',
        productId: 7,
        formulaId: 3,
        totalTons: '10.0',
        status: 'planned',
      );

      final result = await useCase(order);

      expect(result, isA<ApiSuccess<ProductionOrder>>());
      final updated = (result as ApiSuccess<ProductionOrder>).data;
      expect(updated.id, 42);
      expect(updated.status, 'in_progress');
    });
  });
}

class _ProductionOrderRepository implements ProductionOrderRepository {
  final bool empty;

  _ProductionOrderRepository({this.empty = false});

  ProductionOrderQuery? lastQuery;

  @override
  Future<ApiResult<ProductionPage<ProductionOrder>>> loadOrders(
    ProductionOrderQuery query,
  ) async {
    lastQuery = query;
    return ApiSuccess(
      ProductionPage(
        items: empty
            ? []
            : [
                const ProductionOrder(
                  id: 42,
                  orderNo: 'PO-001',
                  productId: 7,
                  formulaId: 3,
                  totalTons: '10.0',
                  status: 'in_progress',
                ),
              ],
        page: query.page,
        totalCount: empty ? 0 : 1,
        hasMore: false,
      ),
    );
  }

  @override
  Future<ApiResult<ProductionOrder>> loadOrder(int id) async {
    return ApiSuccess(
      ProductionOrder(
        id: id,
        orderNo: 'PO-001',
        productId: 7,
        formulaId: 3,
        totalTons: '10.0',
        status: 'planned',
      ),
    );
  }

  @override
  Future<ApiResult<ProductionOrder>> createOrder(ProductionOrderDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<ProductionOrder>> updateOrder(
    int id,
    ProductionOrderDraft draft,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteOrder(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<ProductionPage<ProductionMaterial>>> loadMaterials({
    required int orderId,
    required int page,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<ProductionMaterial>> createMaterial(
    ProductionMaterialDraft draft,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<ProductionMaterial>> updateMaterial(
    int id,
    ProductionMaterialDraft draft,
  ) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteMaterial(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<ProductionOrder>> reserveMaterials(
    ProductionOrder order,
  ) async {
    return ApiSuccess(
      ProductionOrder(
        id: order.id,
        orderNo: order.orderNo,
        productId: order.productId,
        formulaId: order.formulaId,
        totalTons: order.totalTons,
        status: 'in_progress',
      ),
    );
  }

  @override
  Future<ApiResult<ProductionOrder>> updateStatus(int id, String status) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<ProductionLookup>>> searchProducts({
    String? search,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<ProductionLookup>>> searchFormulas({
    String? search,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<ProductionLookup>>> searchWarehouses({
    String? search,
  }) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<ProductionLookup>>> searchReceivedRawMaterials({
    String? search,
  }) =>
      throw UnimplementedError();
}
