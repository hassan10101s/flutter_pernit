import '../../../../core/errors/api_result.dart';
import '../entities/formula.dart';
import '../repos/catalog_repository.dart';

class FormulaActionUseCase {
  final CatalogRepository _repository;
  const FormulaActionUseCase(this._repository);
  Future<ApiResult<Formula>> approve(int id) => _repository.approveFormula(id);
  Future<ApiResult<Formula>> newVersion(int id) =>
      _repository.createFormulaVersion(id);
  Future<ApiResult<Formula>> setDefault(int id) =>
      _repository.setDefaultFormula(id);
}
