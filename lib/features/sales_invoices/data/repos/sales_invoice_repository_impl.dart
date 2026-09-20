import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/sales_invoice.dart';
import '../../domain/repos/sales_invoice_repository.dart';
import '../datasources/sales_invoice_remote_data_source.dart';
import '../models/sales_invoice_model.dart';

class SalesInvoiceRepositoryImpl implements SalesInvoiceRepository {
  final SalesInvoiceRemoteDataSource _dataSource;
  final ApiErrorHandler _errorHandler;

  SalesInvoiceRepositoryImpl(this._dataSource, this._errorHandler);

  @override
  Future<ApiResult<List<SalesInvoice>>> fetchSalesInvoices({
    int page = 1,
    String? search,
    SalesInvoiceStatus? status,
    SalesInvoiceSyncStatus? syncStatus,
  }) async {
    try {
      final result = await _dataSource.fetchSalesInvoices(
        page: page,
        search: search,
        status: status?.name,
        syncStatus: syncStatus?.name,
      );
      final invoices =
          result.items.map(SalesInvoiceModel.fromJson).toList(growable: false);
      return ApiSuccess(invoices);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SalesInvoice>> fetchSalesInvoice(int id) async {
    try {
      final result = await _dataSource.fetchSalesInvoice(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SalesInvoice>> createSalesInvoice(
    SalesInvoiceDraft draft,
  ) async {
    try {
      final model = SalesInvoiceModel.fromDraft(draft);
      final result = await _dataSource.createSalesInvoice(model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SalesInvoice>> updateSalesInvoice(
    int id,
    SalesInvoiceDraft draft,
  ) async {
    try {
      final model = SalesInvoiceModel.fromDraft(draft);
      final result = await _dataSource.updateSalesInvoice(id, model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> deleteSalesInvoice(int id) async {
    try {
      await _dataSource.deleteSalesInvoice(id);
      return const ApiSuccess(null);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
