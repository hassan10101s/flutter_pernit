import '../../../../core/errors/api_result.dart';
import '../repos/production_order_repository.dart';

class DeleteProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const DeleteProductionMaterialUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteMaterial(id);
  }
}
