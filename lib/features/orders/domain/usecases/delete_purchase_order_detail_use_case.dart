import '../../../../core/errors/api_result.dart';
import '../repos/purchase_repository.dart';

class DeletePurchaseOrderDetailUseCase {
  final PurchaseRepository _repository;

  const DeletePurchaseOrderDetailUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteDetail(id);
  }
}
