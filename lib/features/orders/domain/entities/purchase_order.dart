import 'package:equatable/equatable.dart';

class PurchaseOrder extends Equatable {
  final int id;
  final int supplierId;
  final String supplierName;
  final String status;
  final DateTime? expectedDate;
  final String totalAmount;
  final String totalQuantity;
  final String? notes;
  final bool isClosed;
  final DateTime? closedAt;
  final String? closedByUsername;
  final String? closeReason;
  final int? createdById;
  final String? createdByUsername;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PurchaseOrder({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.status,
    required this.totalAmount,
    required this.totalQuantity,
    required this.isClosed,
    this.expectedDate,
    this.notes,
    this.closedAt,
    this.closedByUsername,
    this.closeReason,
    this.createdById,
    this.createdByUsername,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    supplierId,
    supplierName,
    status,
    expectedDate,
    totalAmount,
    totalQuantity,
    notes,
    isClosed,
    closedAt,
    closedByUsername,
    closeReason,
    createdById,
    createdByUsername,
    createdAt,
    updatedAt,
  ];
}
