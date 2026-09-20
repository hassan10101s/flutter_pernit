import '../../../../core/errors/api_result.dart';
import '../entities/product.dart';
import '../repos/catalog_repository.dart';

class LoadProductUseCase {
  final CatalogRepository _repository;
  const LoadProductUseCase(this._repository);
  Future<ApiResult<Product>> call(int id) => _repository.loadProduct(id);
}
