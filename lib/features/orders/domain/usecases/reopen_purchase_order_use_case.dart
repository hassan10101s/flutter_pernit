import '../../../../core/errors/api_result.dart';
import '../entities/purchase_order.dart';
import '../repos/purchase_repository.dart';

class ReopenPurchaseOrderUseCase {
  final PurchaseRepository _repository;

  const ReopenPurchaseOrderUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id, {String? reason}) {
    return _repository.reopenOrder(id, reason: reason);
  }
}
