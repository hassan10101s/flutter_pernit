import '../../../../core/errors/api_result.dart';
import '../entities/catalog_page.dart';
import '../entities/product.dart';
import '../entities/product_query.dart';
import '../repos/catalog_repository.dart';

class LoadProductsUseCase {
  final CatalogRepository _repository;
  const LoadProductsUseCase(this._repository);
  Future<ApiResult<CatalogPage<Product>>> call(ProductQuery query) =>
      _repository.loadProducts(query);
}
