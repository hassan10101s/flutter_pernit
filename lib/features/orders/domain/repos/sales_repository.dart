import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/sales_order.dart';
import '../entities/sales_order_detail.dart';
import '../entities/sales_order_detail_draft.dart';
import '../entities/sales_order_draft.dart';
import '../entities/sales_order_query.dart';

abstract class SalesRepository {
  Future<ApiResult<OrderPage<SalesOrder>>> loadOrders(SalesOrderQuery query);

  Future<ApiResult<SalesOrder>> loadOrder(int id);

  Future<ApiResult<SalesOrder>> createOrder(SalesOrderDraft draft);

  Future<ApiResult<SalesOrder>> updateOrder(int id, SalesOrderDraft draft);

  Future<ApiResult<bool>> deleteOrder(int id);

  Future<ApiResult<OrderPage<SalesOrderDetail>>> loadDetails({
    required int orderId,
    required int page,
  });

  Future<ApiResult<SalesOrderDetail>> createDetail(SalesOrderDetailDraft draft);

  Future<ApiResult<SalesOrderDetail>> updateDetail(
    int id,
    SalesOrderDetailDraft draft,
  );

  Future<ApiResult<bool>> deleteDetail(int id);

  Future<ApiResult<SalesOrder>> updateStatus(int id, String status);
}
