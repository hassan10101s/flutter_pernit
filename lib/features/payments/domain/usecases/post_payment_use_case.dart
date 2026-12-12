import '../../../../core/errors/api_result.dart';
import '../entities/payment.dart';
import '../repos/payment_repository.dart';

class PostPaymentUseCase {
  final PaymentRepository _repository;

  const PostPaymentUseCase(this._repository);

  Future<ApiResult<Payment>> call(int id) => _repository.postPayment(id);
}
