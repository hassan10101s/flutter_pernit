import '../../../../core/errors/api_result.dart';
import '../repos/catalog_repository.dart';

class DeleteProductUseCase {
  final CatalogRepository _repository;
  const DeleteProductUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deleteProduct(id);
}
