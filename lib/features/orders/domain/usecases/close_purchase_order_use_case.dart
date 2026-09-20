import '../../../../core/errors/api_result.dart';
import '../entities/purchase_order.dart';
import '../repos/purchase_repository.dart';

class ClosePurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const ClosePurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, {String? reason}) {
    return _repository.closeOrder(id, reason: reason);
  }
}
