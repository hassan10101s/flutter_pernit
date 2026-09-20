import '../../../../core/errors/api_result.dart';
import '../entities/formula.dart';
import '../repos/catalog_repository.dart';

class LoadFormulaUseCase {
  final CatalogRepository _repository;
  const LoadFormulaUseCase(this._repository);
  Future<ApiResult<Formula>> call(int id) => _repository.loadFormula(id);
}
