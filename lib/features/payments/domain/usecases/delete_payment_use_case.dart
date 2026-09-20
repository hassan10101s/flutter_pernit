import '../../../../core/errors/api_result.dart';
import '../repos/payment_repository.dart';

class DeletePaymentUseCase {
  final PaymentRepository _repository;

  DeletePaymentUseCase(this._repository);

  Future<ApiResult<void>> call(int id) {
    return _repository.deletePayment(id);
  }
}
