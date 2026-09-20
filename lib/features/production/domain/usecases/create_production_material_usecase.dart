import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/production_material.dart';
import '../entities/production_material_draft.dart';
import '../repos/production_order_repository.dart';

class CreateProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const CreateProductionMaterialUseCase(this._repository);

  Future<ApiResult<ProductionMaterial>> call(ProductionMaterialDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<ProductionMaterial>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.createMaterial(draft);
  }
}
