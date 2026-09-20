import 'package:equatable/equatable.dart';

enum PaymentType { incoming, outgoing }

enum PaymentMethod { cash, bank, cheque }

enum PaymentStatus { draft, posted, cancelled }

enum SyncStatus { notReady, pending, synced, failed }

class Payment extends Equatable {
  final int id;
  final String paymentNo;
  final PaymentType paymentType;
  final String invoiceType;
  final int? invoiceId;
  final String amount;
  final DateTime paymentDate;
  final PaymentMethod? paymentMethod;
  final PaymentStatus? status;
  final String? notes;
  final SyncStatus? syncStatus;
  final String? syncError;
  final DateTime? lastSyncAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Payment({
    required this.id,
    required this.paymentNo,
    required this.paymentType,
    required this.invoiceType,
    this.invoiceId,
    required this.amount,
    required this.paymentDate,
    this.paymentMethod,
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
    paymentNo,
    paymentType,
    invoiceType,
    invoiceId,
    amount,
    paymentDate,
    paymentMethod,
    status,
    notes,
    syncStatus,
    syncError,
    lastSyncAt,
    createdAt,
    updatedAt,
  ];
}

class PaymentDraft {
  final String paymentNo;
  final PaymentType paymentType;
  final String invoiceType;
  final int? invoiceId;
  final String amount;
  final DateTime paymentDate;
  final PaymentMethod? paymentMethod;
  final PaymentStatus? status;
  final String? notes;

  const PaymentDraft({
    required this.paymentNo,
    required this.paymentType,
    required this.invoiceType,
    this.invoiceId,
    required this.amount,
    required this.paymentDate,
    this.paymentMethod,
    this.status,
    this.notes,
  });
}
