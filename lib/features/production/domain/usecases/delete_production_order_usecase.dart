import '../../../../core/errors/api_result.dart';
import '../repos/production_order_repository.dart';

class DeleteProductionOrderUseCase {
  final ProductionOrderRepository _repository;

  const DeleteProductionOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}
