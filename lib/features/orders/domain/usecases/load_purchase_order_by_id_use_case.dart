import '../../../../core/errors/api_result.dart';
import '../entities/purchase_order.dart';
import '../repos/purchase_repository.dart';

class LoadPurchaseOrderByIdUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrderByIdUseCase(this._repository);

  Future<ApiResult<PurchaseOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}
