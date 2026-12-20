import 'package:equatable/equatable.dart';

enum InvoiceStatus { draft, posted, cancelled }

enum InvoiceSyncStatus { notReady, pending, synced, failed }

class PurchaseInvoice extends Equatable {
  final int id;
  final String invoiceNo;
  final String? externalReference;
  final bool isExternal;
  final int? purchaseOrder;
  final int supplier;
  final String supplierName;
  final DateTime invoiceDate;
  final String totalAmount;
  final String taxAmount;
  final String netAmount;
  final String? outstandingAmount;
  final List<PurchaseInvoiceLine> lines;
  final InvoiceStatus? status;
  final String? notes;
  final InvoiceSyncStatus? syncStatus;
  final String? syncError;
  final DateTime? lastSyncAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PurchaseInvoice({
    required this.id,
    required this.invoiceNo,
    this.externalReference,
    this.isExternal = false,
    this.purchaseOrder,
    required this.supplier,
    required this.supplierName,
    required this.invoiceDate,
    required this.totalAmount,
    required this.taxAmount,
    required this.netAmount,
    this.outstandingAmount,
    this.lines = const [],
    this.status,
    this.notes,
    this.syncStatus,
    this.syncError,
    this.lastSyncAt,
    this.createdAt,
    this.updatedAt,
  });

  /// أسماء الخامات المميزة في بنود الفاتورة بترتيب ظهورها.
  List<String> get materialNames {
    final seen = <String>{};
    return [
      for (final line in lines)
        if (line.materialName?.trim().isNotEmpty ?? false)
          if (seen.add(line.materialName!.trim())) line.materialName!.trim(),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    invoiceNo,
    externalReference,
    isExternal,
    purchaseOrder,
    supplier,
    supplierName,
    invoiceDate,
    totalAmount,
    taxAmount,
    netAmount,
    outstandingAmount,
    lines,
    status,
    notes,
    syncStatus,
    syncError,
    lastSyncAt,
    createdAt,
    updatedAt,
  ];
}

class PurchaseInvoiceLine extends Equatable {
  final int? receiptId;
  final String? receiptBatchCode;
  final String? materialName;
  final String quantity;
  final String unitCode;
  final String unitPrice;
  final String totalAmount;

  const PurchaseInvoiceLine({
    this.receiptId,
    this.receiptBatchCode,
    this.materialName,
    required this.quantity,
    required this.unitCode,
    required this.unitPrice,
    required this.totalAmount,
  });

  @override
  List<Object?> get props => [
    receiptId,
    receiptBatchCode,
    materialName,
    quantity,
    unitCode,
    unitPrice,
    totalAmount,
  ];
}

class PurchaseInvoiceDraft {
  final String invoiceNo;
  final int? purchaseOrder;
  final int supplier;
  final DateTime invoiceDate;
  final String totalAmount;
  final String taxAmount;
  final String netAmount;
  final InvoiceStatus? status;
  final String? notes;

  const PurchaseInvoiceDraft({
    required this.invoiceNo,
    this.purchaseOrder,
    required this.supplier,
    required this.invoiceDate,
    required this.totalAmount,
    required this.taxAmount,
    required this.netAmount,
    this.status,
    this.notes,
  });
}
