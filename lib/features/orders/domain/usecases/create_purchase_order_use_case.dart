import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/purchase_order.dart';
import '../entities/purchase_order_draft.dart';
import '../repos/purchase_repository.dart';

class CreatePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const CreatePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(PurchaseOrderDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<PurchaseOrder>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.createOrder(draft);
  }
}
