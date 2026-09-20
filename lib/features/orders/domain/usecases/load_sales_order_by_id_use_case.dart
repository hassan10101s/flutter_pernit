import '../../../../core/errors/api_result.dart';
import '../entities/sales_order.dart';
import '../repos/sales_repository.dart';

class LoadSalesOrderByIdUseCase {
  final SalesRepository _repository;

  const LoadSalesOrderByIdUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id) {
    return _repository.loadOrder(id);
  }
}
