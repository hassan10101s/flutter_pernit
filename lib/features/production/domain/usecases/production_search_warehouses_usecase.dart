import '../../../../core/errors/api_result.dart';
import '../entities/production_lookup.dart';
import '../repos/production_order_repository.dart';

class ProductionSearchWarehousesUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchWarehousesUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchWarehouses(search: search);
  }
}
