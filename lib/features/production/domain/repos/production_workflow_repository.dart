import '../entities/material_stock_origin.dart';
import '../entities/packing.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../entities/eligible_material_source.dart';
import '../entities/material_consumption_draft.dart';
import '../entities/material_delivery_draft.dart';
import '../entities/material_reservation_draft.dart';
import '../entities/production_create_draft.dart';
import '../entities/production_lookup.dart';
import '../entities/production_workflow_lookup_type.dart';
import '../entities/production_workflow_order.dart';

typedef ProductionMaterialAvailability = ({
  String requiredKg,
  String warehouseKg,
  String lineSiloKg,
  String availableKg,
  bool sufficient,
});

abstract class ProductionWorkflowRepository {
  Future<ApiResult<List<MaterialStockOrigin>>> loadOrigins({
    required bool returned,
  });

  Future<ApiResult<PackingBoard>> packingBoard();
  Future<ApiResult<List<PackingEvent>>> packingHistory(int id);
  Future<ApiResult<bool>> packingWrite(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  );
  Future<ApiResult<ProductionWorkflowOrder>> loadOrder(int id);
  Future<ApiResult<WorkflowInfo>> loadWorkflow(int id);
  Future<ApiResult<ProductionWorkflowOrder>> createOrder(
    ProductionCreateDraft draft,
  );
  Future<ApiResult<List<ProductionLookup>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
    String? warehouseType,
  });
  Future<ApiResult<PaginatedPage<EligibleMaterialSource>>> loadEligibleSources(
    int orderId,
    int requirementId, {
    int page = 1,
  });
  Future<ApiResult<bool>> reserve(
    int orderId,
    List<MaterialReservationDraft> items,
  );
  Future<ApiResult<bool>> deliver(int orderId, MaterialDeliveryDraft draft);
  Future<ApiResult<List<EligibleMaterialSource>>> loadStandaloneSources(
    int siloId,
    int materialId,
  );
  Future<ApiResult<bool>> loadSiloMaterial(
    int materialId,
    MaterialDeliveryDraft draft,
    String key,
  );
  Future<ApiResult<ProductionMaterialAvailability>> checkMaterialAvailability(
    int orderId,
    int requirementId,
  );
  Future<ApiResult<bool>> consume(int orderId, MaterialConsumptionDraft draft);
  Future<ApiResult<bool>> reverseConsumption(
    int orderId,
    int consumptionId, {
    required String quantity,
    required String unit,
    required String reason,
  });
  Future<ApiResult<bool>> executeAction(
    int orderId,
    String action, {
    Map<String, dynamic>? data,
  });
}
