import '../entities/material_stock_origin.dart';
import '../entities/packing.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/errors/api_result.dart';
import '../entities/production_lookup.dart';
import '../entities/production_workflow_lookup_type.dart';
import '../entities/production_workflow_order.dart';
import '../repos/production_workflow_repository.dart';

class LoadProductionWorkflowUseCase {
  final ProductionWorkflowRepository _repository;
  const LoadProductionWorkflowUseCase(this._repository);
  Future<ApiResult<List<MaterialStockOrigin>>> origins({
    required bool returned,
  }) => _repository.loadOrigins(returned: returned);
  Future<ApiResult<PackingBoard>> board() => _repository.packingBoard();
  Future<ApiResult<List<PackingEvent>>> history(int id) =>
      _repository.packingHistory(id);
  Future<ApiResult<bool>> move(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  ) => _repository.packingWrite(id, action, data, key);
  Future<ApiResult<List<ProductionLookup>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
    String? warehouseType,
  }) => _repository.searchLookups(
    type,
    search: search,
    productId: productId,
    warehouseType: warehouseType,
  );
  Future<ApiResult<(ProductionWorkflowOrder, WorkflowInfo)>> call(
    int id,
  ) async {
    final order = await _repository.loadOrder(id);
    if (order case ApiFailure(:final failure)) return ApiFailure(failure);
    final workflow = await _repository.loadWorkflow(id);
    if (workflow case ApiFailure(:final failure)) return ApiFailure(failure);
    return ApiSuccess((
      (order as ApiSuccess).data,
      (workflow as ApiSuccess).data,
    ));
  }
}
