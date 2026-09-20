import '../../../../core/errors/api_result.dart';
import '../entities/production_order.dart';
import '../entities/production_order_query.dart';
import '../entities/production_page.dart';
import '../repos/production_order_repository.dart';

class LoadProductionOrdersUseCase {
  final ProductionOrderRepository _repository;

  const LoadProductionOrdersUseCase(this._repository);

  Future<ApiResult<ProductionPage<ProductionOrder>>> call(
    ProductionOrderQuery query,
  ) {
    return _repository.loadOrders(query);
  }
}
