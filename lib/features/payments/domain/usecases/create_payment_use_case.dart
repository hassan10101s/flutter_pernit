import '../../../../core/errors/api_result.dart';
import '../entities/payment.dart';
import '../repos/payment_repository.dart';

class CreatePaymentUseCase {
  final PaymentRepository _repository;

  CreatePaymentUseCase(this._repository);

  Future<ApiResult<Payment>> call(PaymentDraft draft) {
    return _repository.createPayment(draft);
  }
}
