import 'package:equatable/equatable.dart';

enum SalesInvoiceStatus { draft, posted, cancelled }

enum SalesInvoiceSyncStatus { notReady, pending, synced, failed }

class SalesInvoice extends Equatable {
  final int id;
  final String invoiceNo;
  final int? salesOrder;
  final int customer;
  final String customerName;
  final DateTime invoiceDate;
  final String totalAmount;
  final String taxAmount;
  final String netAmount;
  final SalesInvoiceStatus? status;
  final String? notes;
  final SalesInvoiceSyncStatus? syncStatus;
  final String? syncError;
  final DateTime? lastSyncAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SalesInvoice({
    required this.id,
    required this.invoiceNo,
    this.salesOrder,
    required this.customer,
    required this.customerName,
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
    salesOrder,
    customer,
    customerName,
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

class SalesInvoiceDraft {
  final String invoiceNo;
  final int? salesOrder;
  final int customer;
  final DateTime invoiceDate;
  final String totalAmount;
  final String taxAmount;
  final String netAmount;
  final SalesInvoiceStatus? status;
  final String? notes;

  const SalesInvoiceDraft({
    required this.invoiceNo,
    this.salesOrder,
    required this.customer,
    required this.invoiceDate,
    required this.totalAmount,
    required this.taxAmount,
    required this.netAmount,
    this.status,
    this.notes,
  });
}
