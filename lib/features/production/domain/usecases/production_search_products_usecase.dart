import '../../../../core/errors/api_result.dart';
import '../entities/production_lookup.dart';
import '../repos/production_order_repository.dart';

class ProductionSearchProductsUseCase {
  final ProductionOrderRepository _repository;

  const ProductionSearchProductsUseCase(this._repository);

  Future<ApiResult<List<ProductionLookup>>> call({String? search}) {
    return _repository.searchProducts(search: search);
  }
}
