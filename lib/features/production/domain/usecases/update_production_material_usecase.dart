import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/production_material.dart';
import '../entities/production_material_draft.dart';
import '../repos/production_order_repository.dart';

class UpdateProductionMaterialUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionMaterialUseCase(this._repository);

  Future<ApiResult<ProductionMaterial>> call(
    int id,
    ProductionMaterialDraft draft,
  ) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<ProductionMaterial>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.updateMaterial(id, draft);
  }
}
