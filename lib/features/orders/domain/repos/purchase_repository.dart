import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/purchase_order.dart';
import '../entities/purchase_order_detail.dart';
import '../entities/purchase_order_detail_draft.dart';
import '../entities/purchase_order_draft.dart';
import '../entities/purchase_order_query.dart';

abstract class PurchaseRepository {
  Future<ApiResult<OrderPage<PurchaseOrder>>> loadOrders(
    PurchaseOrderQuery query,
  );

  Future<ApiResult<PurchaseOrder>> loadOrder(int id);

  Future<ApiResult<PurchaseOrder>> createOrder(PurchaseOrderDraft draft);

  Future<ApiResult<PurchaseOrder>> updateOrder(
    int id,
    PurchaseOrderDraft draft,
  );

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<OrderPage<PurchaseOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  });

  Future<ApiResult<PurchaseOrderDetail>> createDetail(
    PurchaseOrderDetailDraft draft,
  );

  Future<ApiResult<PurchaseOrderDetail>> updateDetail(
    int id,
    PurchaseOrderDetailDraft draft,
  );

  Future<ApiResult<bool>> deleteDetail(int id);

  Future<ApiResult<PurchaseOrder>> closeOrder(int id, {String? reason});

  Future<ApiResult<PurchaseOrder>> reopenOrder(int id, {String? reason});
}
