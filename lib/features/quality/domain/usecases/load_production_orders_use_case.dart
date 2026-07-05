import '../../../../core/errors/api_result.dart';
import '../entities/production_order_lookup.dart';
import '../repos/production_quality_repository.dart';

class LoadProductionOrdersUseCase {
  final ProductionQualityRepository _repository;

  const LoadProductionOrdersUseCase(this._repository);

  Future<ApiResult<List<ProductionOrderLookup>>> call({String? search}) {
    return _repository.loadProductionOrders(search: search);
  }
}
