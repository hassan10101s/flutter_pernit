import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/sales_order_detail.dart';
import '../entities/sales_order_detail_draft.dart';
import '../repos/sales_repository.dart';

class CreateSalesOrderDetailUseCase {
  final SalesRepository _repository;

  const CreateSalesOrderDetailUseCase(this._repository);

  Future<ApiResult<SalesOrderDetail>> call(SalesOrderDetailDraft draft) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<SalesOrderDetail>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return _repository.createDetail(draft);
  }
}
