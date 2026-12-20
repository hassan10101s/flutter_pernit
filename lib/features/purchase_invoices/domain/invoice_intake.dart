import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/value_objects/erp_decimal.dart';

enum ExternalInvoiceKind { sales, purchases }

enum ExternalPurchaseAccount {
  operatingExpense('operating_expense'),
  rawMaterial('raw_material'),
  finishedGoods('finished_goods'),
  costOfSales('cost_of_sales');

  final String wireValue;
  const ExternalPurchaseAccount(this.wireValue);
}

typedef PendingPurchaseReceipt = ({
  int id,
  String number,
  String supplier,
  String material,
  String quantity,
  String unit,
  String unitPrice,
  String accrued,
});
typedef PendingReceiptPage = ({
  List<PendingPurchaseReceipt> rows,
  bool hasMore,
  int totalCount,
});

class ExternalInvoiceDraft {
  final ExternalInvoiceKind kind;
  final int partyId;
  final String reference;
  final String description;
  final DateTime date;
  final ErpDecimal subtotal;
  final ErpDecimal tax;

  const ExternalInvoiceDraft({
    required this.kind,
    required this.partyId,
    required this.reference,
    required this.description,
    required this.date,
    required this.subtotal,
    required this.tax,
  });

  bool get isValid =>
      partyId > 0 &&
      reference.trim().isNotEmpty &&
      description.trim().isNotEmpty &&
      subtotal.isPositive &&
      !tax.isNegative;
}

class ReceiptInvoiceConfirmation {
  final int receiptId;
  final String reference;
  final ErpDecimal unitPrice;
  final ErpDecimal taxPercentage;
  final DateTime date;

  const ReceiptInvoiceConfirmation(
    this.receiptId,
    this.reference,
    this.unitPrice,
    this.taxPercentage,
    this.date,
  );

  bool get isValid =>
      receiptId > 0 &&
      reference.trim().isNotEmpty &&
      unitPrice.isPositive &&
      !taxPercentage.isNegative &&
      taxPercentage.compareTo(ErpDecimal.parse('100')) <= 0;
}

abstract interface class InvoiceIntakeRepository {
  Future<ApiResult<PendingReceiptPage>> pending(int page);
  Future<ApiResult<int>> addExternal(ExternalInvoiceDraft draft, String key);
  Future<ApiResult<int>> confirmReceipt(
    ReceiptInvoiceConfirmation draft,
    String key,
  );
  Future<ApiResult<int>> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  );
}

class InvoiceIntake {
  final InvoiceIntakeRepository _repository;
  const InvoiceIntake(this._repository);

  Future<ApiResult<PendingReceiptPage>> pending(int page) =>
      _repository.pending(page);

  Future<ApiResult<int>> addExternal(
    ExternalInvoiceDraft draft,
    String key,
  ) async {
    if (!draft.isValid) return _invalid;
    return _repository.addExternal(draft, key);
  }

  Future<ApiResult<int>> confirmReceipt(
    ReceiptInvoiceConfirmation draft,
    String key,
  ) async {
    if (!draft.isValid) return _invalid;
    return _repository.confirmReceipt(draft, key);
  }

  Future<ApiResult<int>> postExternalPurchase(
    int invoiceId,
    ExternalPurchaseAccount account,
  ) async {
    if (invoiceId <= 0) return _invalid;
    return _repository.postExternalPurchase(invoiceId, account);
  }

  static const _invalid = ApiFailure<int>(
    Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
  );
}
