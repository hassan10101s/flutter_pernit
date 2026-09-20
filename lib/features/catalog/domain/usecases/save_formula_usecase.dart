import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/formula.dart';
import '../entities/formula_draft.dart';
import '../repos/catalog_repository.dart';

class SaveFormulaUseCase {
  final CatalogRepository _repository;
  const SaveFormulaUseCase(this._repository);
  Future<ApiResult<Formula>> call(FormulaDraft draft, {int? id}) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<Formula>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return id == null
        ? _repository.createFormula(draft)
        : _repository.updateFormula(id, draft);
  }
}
