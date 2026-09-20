import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/payment.dart';

class PaymentModel extends Payment {
  const PaymentModel({
    required super.id,
    required super.paymentNo,
    required super.paymentType,
    required super.invoiceType,
    super.invoiceId,
    required super.amount,
    required super.paymentDate,
    super.paymentMethod,
    super.status,
    super.notes,
    super.syncStatus,
    super.syncError,
    super.lastSyncAt,
    super.createdAt,
    super.updatedAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: readInt(json['id']) ?? 0,
      paymentNo: readString(json['payment_no']) ?? '',
      paymentType: _parsePaymentType(readString(json['payment_type'])),
      invoiceType: readString(json['invoice_type']) ?? '',
      invoiceId: readInt(json['invoice_id']),
      amount: readString(json['amount']) ?? '0',
      paymentDate: readDate(json['payment_date']) ?? DateTime.now(),
      paymentMethod: _parsePaymentMethod(readString(json['payment_method'])),
      status: _parsePaymentStatus(readString(json['status'])),
      notes: readString(json['notes']),
      syncStatus: _parseSyncStatus(readString(json['sync_status'])),
      syncError: readString(json['sync_error']),
      lastSyncAt: readDate(json['last_sync_at']),
      createdAt: readDate(json['created_at']),
      updatedAt: readDate(json['updated_at']),
    );
  }

  factory PaymentModel.fromDraft(PaymentDraft draft) {
    return PaymentModel(
      id: 0,
      paymentNo: draft.paymentNo,
      paymentType: draft.paymentType,
      invoiceType: draft.invoiceType,
      invoiceId: draft.invoiceId,
      amount: draft.amount,
      paymentDate: draft.paymentDate,
      paymentMethod: draft.paymentMethod,
      status: draft.status,
      notes: draft.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'payment_no': paymentNo,
    'payment_type': paymentType.name,
    'invoice_type': invoiceType,
    if (invoiceId != null) 'invoice_id': invoiceId,
    'amount': amount,
    'payment_date':
        '${paymentDate.year.toString().padLeft(4, '0')}-'
        '${paymentDate.month.toString().padLeft(2, '0')}-'
        '${paymentDate.day.toString().padLeft(2, '0')}',
    if (paymentMethod != null)
      'payment_method': paymentMethod!.name,
    if (status != null) 'status': status!.name,
    if (notes != null) 'notes': notes,
  };

  static PaymentType _parsePaymentType(String? value) {
    return switch (value) {
      'incoming' => PaymentType.incoming,
      'outgoing' => PaymentType.outgoing,
      _ => PaymentType.incoming,
    };
  }

  static PaymentMethod? _parsePaymentMethod(String? value) {
    return switch (value) {
      'cash' => PaymentMethod.cash,
      'bank' => PaymentMethod.bank,
      'cheque' => PaymentMethod.cheque,
      _ => null,
    };
  }

  static PaymentStatus? _parsePaymentStatus(String? value) {
    return switch (value) {
      'draft' => PaymentStatus.draft,
      'posted' => PaymentStatus.posted,
      'cancelled' => PaymentStatus.cancelled,
      _ => null,
    };
  }

  static SyncStatus? _parseSyncStatus(String? value) {
    return switch (value) {
      'not_ready' => SyncStatus.notReady,
      'pending' => SyncStatus.pending,
      'synced' => SyncStatus.synced,
      'failed' => SyncStatus.failed,
      _ => null,
    };
  }
}
