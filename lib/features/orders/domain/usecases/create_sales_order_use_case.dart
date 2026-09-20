import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/sales_order.dart';
import '../entities/sales_order_draft.dart';
import '../repos/sales_repository.dart';

class CreateSalesOrderUseCase {
  final SalesRepository _repository;

  const CreateSalesOrderUseCase(this._repository);

  Future<ApiResult<SalesOrder>> call(SalesOrderDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<SalesOrder>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.createOrder(draft);
  }
}
