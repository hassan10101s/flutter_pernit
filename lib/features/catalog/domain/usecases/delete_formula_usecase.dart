import '../../../../core/errors/api_result.dart';
import '../repos/catalog_repository.dart';

class DeleteFormulaUseCase {
  final CatalogRepository _repository;
  const DeleteFormulaUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deleteFormula(id);
}
