import '../../../../core/errors/api_result.dart';
import '../repos/sales_repository.dart';

class DeleteSalesOrderDetailUseCase {
  final SalesRepository _repository;

  const DeleteSalesOrderDetailUseCase(this._repository);

  Future<ApiResult<bool>> call(int id) {
    return _repository.deleteDetail(id);
  }
}
