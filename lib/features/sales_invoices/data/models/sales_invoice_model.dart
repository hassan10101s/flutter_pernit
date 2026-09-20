import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/sales_invoice.dart';

class SalesInvoiceModel extends SalesInvoice {
  const SalesInvoiceModel({
    required super.id,
    required super.invoiceNo,
    super.salesOrder,
    required super.customer,
    required super.customerName,
    required super.invoiceDate,
    required super.totalAmount,
    required super.taxAmount,
    required super.netAmount,
    super.status,
    super.notes,
    super.syncStatus,
    super.syncError,
    super.lastSyncAt,
    super.createdAt,
    super.updatedAt,
  });

  factory SalesInvoiceModel.fromJson(Map<String, dynamic> json) {
    return SalesInvoiceModel(
      id: readInt(json['id']) ?? 0,
      invoiceNo: readString(json['invoice_no']) ?? '',
      salesOrder: readInt(json['sales_order']),
      customer: readInt(json['customer']) ?? 0,
      customerName: readString(json['customer_name']) ?? '',
      invoiceDate: readDate(json['invoice_date']) ?? DateTime.now(),
      totalAmount: readString(json['total_amount']) ?? '0',
      taxAmount: readString(json['tax_amount']) ?? '0',
      netAmount: readString(json['net_amount']) ?? '0',
      status: _parseSalesInvoiceStatus(readString(json['status'])),
      notes: readString(json['notes']),
      syncStatus: _parseSyncStatus(readString(json['sync_status'])),
      syncError: readString(json['sync_error']),
      lastSyncAt: readDate(json['last_sync_at']),
      createdAt: readDate(json['created_at']),
      updatedAt: readDate(json['updated_at']),
    );
  }

  factory SalesInvoiceModel.fromDraft(SalesInvoiceDraft draft) {
    return SalesInvoiceModel(
      id: 0,
      invoiceNo: draft.invoiceNo,
      salesOrder: draft.salesOrder,
      customer: draft.customer,
      customerName: '',
      invoiceDate: draft.invoiceDate,
      totalAmount: draft.totalAmount,
      taxAmount: draft.taxAmount,
      netAmount: draft.netAmount,
      status: draft.status,
      notes: draft.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'invoice_no': invoiceNo,
    if (salesOrder != null) 'sales_order': salesOrder,
    'customer': customer,
    'invoice_date':
        '${invoiceDate.year.toString().padLeft(4, '0')}-'
        '${invoiceDate.month.toString().padLeft(2, '0')}-'
        '${invoiceDate.day.toString().padLeft(2, '0')}',
    'total_amount': totalAmount,
    'tax_amount': taxAmount,
    'net_amount': netAmount,
    if (status != null) 'status': status!.name,
    if (notes != null) 'notes': notes,
  };

  static SalesInvoiceStatus? _parseSalesInvoiceStatus(String? value) {
    return switch (value) {
      'draft' => SalesInvoiceStatus.draft,
      'posted' => SalesInvoiceStatus.posted,
      'cancelled' => SalesInvoiceStatus.cancelled,
      _ => null,
    };
  }

  static SalesInvoiceSyncStatus? _parseSyncStatus(String? value) {
    return switch (value) {
      'not_ready' => SalesInvoiceSyncStatus.notReady,
      'pending' => SalesInvoiceSyncStatus.pending,
      'synced' => SalesInvoiceSyncStatus.synced,
      'failed' => SalesInvoiceSyncStatus.failed,
      _ => null,
    };
  }
}
