import '../../../../core/errors/api_result.dart';
import '../entities/payment.dart';

abstract class PaymentRepository {
  Future<ApiResult<List<Payment>>> fetchPayments({
    int page = 1,
    String? search,
    PaymentType? paymentType,
    PaymentMethod? paymentMethod,
    PaymentStatus? status,
    SyncStatus? syncStatus,
  });

  Future<ApiResult<Payment>> fetchPayment(int id);

  Future<ApiResult<Payment>> createPayment(PaymentDraft draft);

  Future<ApiResult<Payment>> updatePayment(int id, PaymentDraft draft);

  Future<ApiResult<Payment>> postPayment(int id);

  Future<ApiResult<void>> deletePayment(int id);
}
