import 'package:equatable/equatable.dart';

enum InvoiceStatus { draft, posted, cancelled }

enum InvoiceSyncStatus { notReady, pending, synced, failed }

class PurchaseInvoice extends Equatable {
  final int id;
  final String invoiceNo;
  final int? purchaseOrder;
  final int supplier;
  final String supplierName;
  final DateTime invoiceDate;
  final String totalAmount;
  final String taxAmount;
  final String netAmount;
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
    this.purchaseOrder,
    required this.supplier,
    required this.supplierName,
    required this.invoiceDate,
    required this.totalAmount,
    required this.taxAmount,
    required this.netAmount,
    this.status,
    this.notes,
    this.syncStatus,
    this.syncError,
    this.lastSyncAt,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    invoiceNo,
    purchaseOrder,
    supplier,
    supplierName,
    invoiceDate,
    totalAmount,
    taxAmount,
    netAmount,
    status,
    notes,
    syncStatus,
    syncError,
    lastSyncAt,
    createdAt,
    updatedAt,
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
