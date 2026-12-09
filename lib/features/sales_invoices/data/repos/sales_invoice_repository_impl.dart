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
  Future<ApiResult<SalesInvoicePage>> fetchSalesInvoices({
    int page = 1,
    String? search,
  }) async {
    try {
      final result = await _dataSource.fetchSalesInvoices(
        page: page,
        search: search,
      );
      final invoices = result.items
          .map(SalesInvoiceModel.fromJson)
          .toList(growable: false);
      return ApiSuccess(
        SalesInvoicePage(
          items: invoices,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
        ),
      );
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
  Future<ApiResult<SalesInvoice>> priceSalesInvoice(
    int id,
    SalesInvoicePricing pricing,
  ) async {
    try {
      final result = await _dataSource.priceSalesInvoice(id, pricing);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SalesInvoice>> postSalesInvoice(int id) async {
    try {
      final result = await _dataSource.postSalesInvoice(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
