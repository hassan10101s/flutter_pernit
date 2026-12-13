import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/purchase_invoice.dart';

class PurchaseInvoiceModel extends PurchaseInvoice {
  const PurchaseInvoiceModel({
    required super.id,
    required super.invoiceNo,
    super.externalReference,
    super.isExternal,
    super.purchaseOrder,
    required super.supplier,
    required super.supplierName,
    required super.invoiceDate,
    required super.totalAmount,
    required super.taxAmount,
    required super.netAmount,
    super.outstandingAmount,
    super.lines,
    super.status,
    super.notes,
    super.syncStatus,
    super.syncError,
    super.lastSyncAt,
    super.createdAt,
    super.updatedAt,
  });

  factory PurchaseInvoiceModel.fromJson(Map<String, dynamic> json) {
    return PurchaseInvoiceModel(
      id: readInt(json['id']) ?? 0,
      invoiceNo: readString(json['invoice_no']) ?? '',
      externalReference: readString(json['external_reference']),
      isExternal: json['is_external'] == true,
      purchaseOrder: readInt(json['purchase_order']),
      supplier: readInt(json['supplier']) ?? 0,
      supplierName: readString(json['supplier_name']) ?? '',
      invoiceDate: readDate(json['invoice_date']) ?? DateTime.now(),
      totalAmount: readString(json['total_amount']) ?? '0',
      taxAmount: readString(json['tax_amount']) ?? '0',
      netAmount: readString(json['net_amount']) ?? '0',
      outstandingAmount: readString(json['outstanding_amount']),
      lines: [
        for (final line in listOfMapsFromPayload(json['lines']))
          PurchaseInvoiceLine(
            receiptId: readInt(line['receipt']),
            receiptBatchCode: readString(line['receipt_batch_code']),
            materialName: readString(line['material_name']),
            quantity: readString(line['quantity']) ?? '',
            unitCode: readString(line['unit_code']) ?? '',
            unitPrice: readString(line['unit_price']) ?? '',
            totalAmount: readString(line['total_amount']) ?? '',
          ),
      ],
      status: _parseInvoiceStatus(readString(json['status'])),
      notes: readString(json['notes']),
      syncStatus: _parseSyncStatus(readString(json['sync_status'])),
      syncError: readString(json['sync_error']),
      lastSyncAt: readDate(json['last_sync_at']),
      createdAt: readDate(json['created_at']),
      updatedAt: readDate(json['updated_at']),
    );
  }

  factory PurchaseInvoiceModel.fromDraft(PurchaseInvoiceDraft draft) {
    return PurchaseInvoiceModel(
      id: 0,
      invoiceNo: draft.invoiceNo,
      purchaseOrder: draft.purchaseOrder,
      supplier: draft.supplier,
      supplierName: '',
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
    if (purchaseOrder != null) 'purchase_order': purchaseOrder,
    'supplier': supplier,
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

  static InvoiceStatus? _parseInvoiceStatus(String? value) {
    return switch (value) {
      'draft' => InvoiceStatus.draft,
      'posted' => InvoiceStatus.posted,
      'cancelled' => InvoiceStatus.cancelled,
      _ => null,
    };
  }

  static InvoiceSyncStatus? _parseSyncStatus(String? value) {
    return switch (value) {
      'not_ready' => InvoiceSyncStatus.notReady,
      'pending' => InvoiceSyncStatus.pending,
      'synced' => InvoiceSyncStatus.synced,
      'failed' => InvoiceSyncStatus.failed,
      _ => null,
    };
  }
}
