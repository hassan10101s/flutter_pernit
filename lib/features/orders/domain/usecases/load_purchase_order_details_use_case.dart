import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/purchase_order_detail.dart';
import '../repos/purchase_repository.dart';

class LoadPurchaseOrderDetailsUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrderDetailsUseCase(this._repository);

  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> call({
    required int orderId,
    required int page,
  }) {
    return _repository.loadDetails(orderId: orderId, page: page);
  }
}
