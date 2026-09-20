import '../../../../core/errors/api_result.dart';
import '../repos/sales_repository.dart';

class DeleteSalesOrderUseCase {
  final SalesRepository _repository;

  const DeleteSalesOrderUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteOrder(id);
  }
}
