import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/sales_order.dart';
import '../entities/sales_order_draft.dart';
import '../repos/sales_repository.dart';

class UpdateSalesOrderUseCase {
  final SalesRepository _repository;

  const UpdateSalesOrderUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(int id, SalesOrderDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<SalesOrder>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.updateOrder(id, draft);
  }
}
