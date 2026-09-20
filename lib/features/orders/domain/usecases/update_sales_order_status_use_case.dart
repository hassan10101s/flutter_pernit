import '../../../../core/errors/api_result.dart';
import '../entities/sales_order.dart';
import '../repos/sales_repository.dart';

class UpdateSalesOrderStatusUseCase {
  final SalesRepository _repository;

  const UpdateSalesOrderStatusUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id, String status) {
    return _repository.updateStatus(id, status);
  }
}
