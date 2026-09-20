import '../../../../core/errors/api_result.dart';
import '../entities/payment.dart';
import '../repos/payment_repository.dart';

class LoadPaymentsUseCase {
  final PaymentRepository _repository;

  LoadPaymentsUseCase(this._repository);

  Future<ApiResult<List<Payment>>> call({
    int page = 1,
    String? search,
    PaymentType? paymentType,
    PaymentMethod? paymentMethod,
    PaymentStatus? status,
    SyncStatus? syncStatus,
  }) {
    return _repository.fetchPayments(
      page: page,
      search: search,
      paymentType: paymentType,
      paymentMethod: paymentMethod,
      status: status,
      syncStatus: syncStatus,
    );
  }
}
