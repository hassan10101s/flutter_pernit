import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/purchase_order.dart';
import '../entities/purchase_order_query.dart';
import '../repos/purchase_repository.dart';

class LoadPurchaseOrdersUseCase {
  final PurchaseRepository _repository;

  const LoadPurchaseOrdersUseCase(this._repository);

  Future<ApiResult<OrderPage<PurchaseOrder>>> call(PurchaseOrderQuery query) {
    return _repository.loadOrders(query);
  }
}
