import '../../../../core/errors/api_result.dart';
import '../repos/catalog_repository.dart';

class DeleteProductPackageUseCase {
  final CatalogRepository _repository;
  const DeleteProductPackageUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deletePackage(id);
}
