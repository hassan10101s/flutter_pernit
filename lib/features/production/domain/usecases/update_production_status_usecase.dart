import '../../../../core/errors/api_result.dart';
import '../entities/production_order.dart';
import '../repos/production_order_repository.dart';

class UpdateProductionStatusUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionStatusUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id, String status) {
    return _repository.updateStatus(id, status);
  }
}
