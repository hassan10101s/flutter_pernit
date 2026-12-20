import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/helpers/json_helpers.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../../../core/network/network_guard.dart';
import '../../../core/pagination/page_payload.dart';
import '../domain/invoice_intake.dart';

class InvoiceIntakeRemoteDataSource {
  final Dio _dio;
  const InvoiceIntakeRemoteDataSource(this._dio);

  Future<PendingReceiptPage> pending(int page) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.purchaseInvoicePendingReceipts,
      queryParameters: {'page': page},
    );
    final payload = pageFromPayload(response.data);
    return (
      rows: [
        for (final item in payload.items)
          if ((readInt(item['id']) ?? 0) > 0)
            (
              id: readInt(item['id'])!,
              number:
                  readString(item['receipt_batch_code']) ??
                  item['id'].toString(),
              supplier: readString(item['supplier_name']) ?? '',
              material: readString(item['material_name']) ?? '',
              quantity: readString(item['quantity']) ?? '',
              unit: readString(item['entered_unit']) ?? '',
              unitPrice: readString(item['unit_price']) ?? '',
              accrued: readString(item['receipt_value']) ?? '',
            ),
      ],
      hasMore: payload.hasMore,
      totalCount: payload.totalCount,
    );
  }

  Future<int> addExternal(ExternalInvoiceDraft draft, String key) => _post(
    draft.kind == ExternalInvoiceKind.sales
        ? ApiConstants.externalSalesInvoice
        : ApiConstants.externalPurchaseInvoice,
    {
      'party_id': draft.partyId,
      'reference': draft.reference.trim(),
      'description': draft.description.trim(),
      'invoice_date': draft.date.toIso8601String().split('T').first,
      'subtotal': draft.subtotal.value,
      'tax_amount': draft.tax.value,
    },
    key,
  );

  Future<int> confirmReceipt(ReceiptInvoiceConfirmation draft, String key) =>
      _post(ApiConstants.purchaseInvoiceConfirmReceipt, {
        'receipt_id': draft.receiptId,
        'reference': draft.reference.trim(),
        'invoice_date': draft.date.toIso8601String().split('T').first,
        'unit_price': draft.unitPrice.value,
        'tax_percentage': draft.taxPercentage.value,
      }, key);

  Future<int> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  ) => _post('${ApiConstants.purchaseInvoices}$invoiceId/post-external/', {
    'debit_account': account.wireValue,
  });

  Future<int> _post(
    String endpoint,
    Map<String, Object> payload, [
    String? key,
  ]) async {
    final response = await _dio.post<Map<String, dynamic>>(
      endpoint,
      data: payload,
      options: key == null
          ? null
          : Options(
              extra: {
                IdempotencyInterceptor.requiredExtraKey: true,
                IdempotencyInterceptor.valueExtraKey: key,
              },
            ),
    );
    final id = readInt(response.data?['id']);
    if (id == null || id < 1) {
      throw const FormatException('Invoice identifier is missing');
    }
    return id;
  }
}

class InvoiceIntakeRepositoryImpl implements InvoiceIntakeRepository {
  final InvoiceIntakeRemoteDataSource _remote;
  final ConnectionChecker _connection;
  final ApiErrorHandler _errors;
  final EnvConfig _config;

  const InvoiceIntakeRepositoryImpl(
    this._remote,
    this._connection,
    this._errors,
    this._config,
  );

  @override
  Future<ApiResult<PendingReceiptPage>> pending(int page) =>
      _call(() => _remote.pending(page));

  @override
  Future<ApiResult<int>> addExternal(ExternalInvoiceDraft draft, String key) =>
      _call(() => _remote.addExternal(draft, key));

  @override
  Future<ApiResult<int>> confirmReceipt(
    ReceiptInvoiceConfirmation draft,
    String key,
  ) => _call(() => _remote.confirmReceipt(draft, key));

  @override
  Future<ApiResult<int>> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  ) => _call(() => _remote.postExternalPurchase(invoiceId, account));

  Future<ApiResult<T>> _call<T>(Future<T> Function() request) async {
    final blocked = await ensureNetwork<T>(_config, _connection);
    if (blocked != null) return blocked;
    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_errors.handle(error));
    }
  }
}
