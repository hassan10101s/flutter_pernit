import '../../../../core/errors/api_result.dart';
import '../entities/production_order_lookup.dart';
import '../repos/production_quality_repository.dart';

class LoadProductionOrderByIdUseCase {
  final ProductionQualityRepository _repository;

  const LoadProductionOrderByIdUseCase(this._repository);

  Future<ApiResult<ProductionOrderLookup>> call(int id) {
    return _repository.loadProductionOrderById(id);
  }
}
