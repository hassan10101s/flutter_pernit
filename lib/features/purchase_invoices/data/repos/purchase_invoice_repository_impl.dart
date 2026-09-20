import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../../domain/repos/purchase_invoice_repository.dart';
import '../datasources/purchase_invoice_remote_data_source.dart';
import '../models/purchase_invoice_model.dart';

class PurchaseInvoiceRepositoryImpl implements PurchaseInvoiceRepository {
  final PurchaseInvoiceRemoteDataSource _dataSource;
  final ApiErrorHandler _errorHandler;

  PurchaseInvoiceRepositoryImpl(this._dataSource, this._errorHandler);

  @override
  Future<ApiResult<List<PurchaseInvoice>>> fetchPurchaseInvoices({
    int page = 1,
    String? search,
    InvoiceStatus? status,
    InvoiceSyncStatus? syncStatus,
  }) async {
    try {
      final result = await _dataSource.fetchPurchaseInvoices(
        page: page,
        search: search,
        status: status?.name,
        syncStatus: syncStatus?.name,
      );
      final invoices =
          result.items.map(PurchaseInvoiceModel.fromJson).toList(growable: false);
      return ApiSuccess(invoices);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<PurchaseInvoice>> fetchPurchaseInvoice(int id) async {
    try {
      final result = await _dataSource.fetchPurchaseInvoice(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<PurchaseInvoice>> createPurchaseInvoice(
    PurchaseInvoiceDraft draft,
  ) async {
    try {
      final model = PurchaseInvoiceModel.fromDraft(draft);
      final result = await _dataSource.createPurchaseInvoice(model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<PurchaseInvoice>> updatePurchaseInvoice(
    int id,
    PurchaseInvoiceDraft draft,
  ) async {
    try {
      final model = PurchaseInvoiceModel.fromDraft(draft);
      final result = await _dataSource.updatePurchaseInvoice(id, model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> deletePurchaseInvoice(int id) async {
    try {
      await _dataSource.deletePurchaseInvoice(id);
      return const ApiSuccess(null);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
