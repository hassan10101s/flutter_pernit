import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/purchase_order_detail.dart';
import '../entities/purchase_order_detail_draft.dart';
import '../repos/purchase_repository.dart';

class CreatePurchaseOrderDetailUseCase {
  final PurchaseRepository _repository;

  const CreatePurchaseOrderDetailUseCase(this._repository);

  Future<ApiResult<PurchaseOrderDetail>> call(PurchaseOrderDetailDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<PurchaseOrderDetail>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.createDetail(draft);
  }
}
