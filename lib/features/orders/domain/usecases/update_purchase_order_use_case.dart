import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/purchase_order.dart';
import '../entities/purchase_order_draft.dart';
import '../repos/purchase_repository.dart';

class UpdatePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const UpdatePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, PurchaseOrderDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<PurchaseOrder>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.updateOrder(id, draft);
  }
}
