import '../../../../core/errors/api_result.dart';
import '../entities/product_quality_workflow_entities.dart';
import '../repos/product_quality_workflow_repository.dart';

class LoadProductQualityWorkspaceUseCase {
  final ProductQualityWorkflowRepository _repository;

  const LoadProductQualityWorkspaceUseCase(this._repository);

  Future<ApiResult<ProductQualityWorkspace>> call(int orderId) =>
      _repository.loadWorkspace(orderId);
}
