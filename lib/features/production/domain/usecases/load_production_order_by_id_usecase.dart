import '../../../../core/errors/api_result.dart';
import '../entities/production_order.dart';
import '../repos/production_order_repository.dart';

class LoadProductionOrderByIdUseCase {
  final ProductionOrderRepository _repository;

  const LoadProductionOrderByIdUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}
