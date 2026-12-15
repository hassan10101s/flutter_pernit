import '../../../../core/errors/api_result.dart';
import '../entities/product_package_spec.dart';
import '../repos/catalog_repository.dart';

class LoadProductPackagesUseCase {
  final CatalogRepository _repository;
  const LoadProductPackagesUseCase(this._repository);

  Future<ApiResult<List<ProductPackageSpec>>> call(int productId) =>
      _repository.loadPackages(productId);
}
