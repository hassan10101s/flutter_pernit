import '../../../../core/errors/api_result.dart';
import '../entities/order_page.dart';
import '../entities/sales_order_detail.dart';
import '../repos/sales_repository.dart';

class LoadSalesOrderDetailsUseCase {
  final SalesRepository _repository;

  const LoadSalesOrderDetailsUseCase(this._repository);

  Future<ApiResult<OrderPage<SalesOrderDetail>>> call({
    required int orderId,
    required int page,
  }) {
    return _repository.loadDetails(orderId: orderId, page: page);
  }
}
