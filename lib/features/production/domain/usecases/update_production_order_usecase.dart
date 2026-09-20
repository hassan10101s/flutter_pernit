import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/production_order.dart';
import '../entities/production_order_draft.dart';
import '../repos/production_order_repository.dart';

class UpdateProductionOrderUseCase {
  final ProductionOrderRepository _repository;

  const UpdateProductionOrderUseCase(this._repository);

  Future<ApiResult<ProductionOrder>> call(int id, ProductionOrderDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<ProductionOrder>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.updateOrder(id, draft);
  }
}
