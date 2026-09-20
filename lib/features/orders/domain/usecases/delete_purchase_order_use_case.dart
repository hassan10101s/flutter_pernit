import '../../../../core/errors/api_result.dart';
import '../repos/purchase_repository.dart';

class DeletePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const DeletePurchaseOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}
