import '../../../../core/errors/api_result.dart';
import '../entities/production_order.dart';
import '../repos/production_order_repository.dart';

class ReserveMaterialsUseCase {
  final ProductionOrderRepository _repository;

  const ReserveMaterialsUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(ProductionOrder order) {
    return _repository.reserveMaterials(order);
  }
}
