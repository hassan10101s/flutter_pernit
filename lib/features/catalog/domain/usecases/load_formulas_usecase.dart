import '../../../../core/errors/api_result.dart';
import '../entities/catalog_page.dart';
import '../entities/formula.dart';
import '../entities/formula_query.dart';
import '../repos/catalog_repository.dart';

class LoadFormulasUseCase {
  final CatalogRepository _repository;
  const LoadFormulasUseCase(this._repository);
  Future<ApiResult<CatalogPage<Formula>>> call(FormulaQuery query) =>
      _repository.loadFormulas(query);
}
