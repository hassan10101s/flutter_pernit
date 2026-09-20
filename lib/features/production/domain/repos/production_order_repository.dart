import '../../../../core/errors/api_result.dart';
import '../entities/production_lookup.dart';
import '../entities/production_material.dart';
import '../entities/production_material_draft.dart';
import '../entities/production_order.dart';
import '../entities/production_order_draft.dart';
import '../entities/production_order_query.dart';
import '../entities/production_page.dart';

abstract class ProductionOrderRepository {
  Future<ApiResult<ProductionPage<ProductionOrder>>> loadOrders(
    ProductionOrderQuery query,
  );

  Future<ApiResult<ProductionOrder>> loadOrder(int id);

  Future<ApiResult<ProductionOrder>> createOrder(ProductionOrderDraft draft);

  Future<ApiResult<ProductionOrder>> updateOrder(
    int id,
    ProductionOrderDraft draft,
  );

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<ProductionPage<ProductionMaterial>>> loadMaterials({
    required int orderId,
    required int page,
  });

  Future<ApiResult<ProductionMaterial>> createMaterial(
    ProductionMaterialDraft draft,
  );

  Future<ApiResult<ProductionMaterial>> updateMaterial(
    int id,
    ProductionMaterialDraft draft,
  );

  Future<ApiResult<bool>> deleteMaterial(int id);

  Future<ApiResult<ProductionOrder>> reserveMaterials(ProductionOrder order);

  Future<ApiResult<ProductionOrder>> updateStatus(int id, String status);

  Future<ApiResult<List<ProductionLookup>>> searchProducts({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchFormulas({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchWarehouses({String? search});

  Future<ApiResult<List<ProductionLookup>>> searchReceivedRawMaterials({
    String? search,
  });
}
