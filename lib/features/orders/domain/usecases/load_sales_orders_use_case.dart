import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/sales_order.dart';
import '../entities/sales_order_query.dart';
import '../repos/sales_repository.dart';

class LoadSalesOrdersUseCase {
  final SalesRepository _repository;

  const LoadSalesOrdersUseCase(this._repository);

  Future<ApiResult<OrderPage<SalesOrder>>> call(SalesOrderQuery query) {
    return _repository.loadOrders(query);
  }
}
