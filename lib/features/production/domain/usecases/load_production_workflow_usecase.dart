import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/errors/api_result.dart';
import '../entities/production_workflow_order.dart';
import '../repos/production_workflow_repository.dart';

class LoadProductionWorkflowUseCase {
  final ProductionWorkflowRepository _repository;
  const LoadProductionWorkflowUseCase(this._repository);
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
