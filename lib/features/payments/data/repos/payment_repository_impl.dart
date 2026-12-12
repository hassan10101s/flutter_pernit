import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repos/payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';
import '../models/payment_model.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final PaymentRemoteDataSource _dataSource;
  final ApiErrorHandler _errorHandler;

  PaymentRepositoryImpl(this._dataSource, this._errorHandler);

  @override
  Future<ApiResult<List<Payment>>> fetchPayments({
    int page = 1,
    String? search,
    PaymentType? paymentType,
    PaymentMethod? paymentMethod,
    PaymentStatus? status,
    SyncStatus? syncStatus,
  }) async {
    try {
      final result = await _dataSource.fetchPayments(
        page: page,
        search: search,
        paymentType: paymentType?.name,
        paymentMethod: paymentMethod?.name,
        status: status?.name,
        syncStatus: syncStatus?.name,
      );
      final payments = result.items
          .map(PaymentModel.fromJson)
          .toList(growable: false);
      return ApiSuccess(payments);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<Payment>> fetchPayment(int id) async {
    try {
      final result = await _dataSource.fetchPayment(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<Payment>> createPayment(PaymentDraft draft) async {
    try {
      final model = PaymentModel.fromDraft(draft);
      final result = await _dataSource.createPayment(model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<Payment>> updatePayment(int id, PaymentDraft draft) async {
    try {
      final model = PaymentModel.fromDraft(draft);
      final result = await _dataSource.updatePayment(id, model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<Payment>> postPayment(int id) async {
    try {
      return ApiSuccess(await _dataSource.postPayment(id));
    } catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<void>> deletePayment(int id) async {
    try {
      await _dataSource.deletePayment(id);
      return const ApiSuccess(null);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
