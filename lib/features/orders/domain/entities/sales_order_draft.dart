import 'package:equatable/equatable.dart';

class SalesOrderDraft extends Equatable {
  final String orderNo;
  final int customerId;
  final int warehouseSourceId;
  final String status;
  final DateTime? deliveryDate;
  final String? totalOrdered;
  final String? totalLoaded;
  final String? notes;

  const SalesOrderDraft({
    required this.orderNo,
    required this.customerId,
    required this.warehouseSourceId,
    this.status = 'draft',
    this.deliveryDate,
    this.totalOrdered,
    this.totalLoaded,
    this.notes,
  });

  bool get isValid {
    return orderNo.trim().isNotEmpty &&
        customerId > 0 &&
        warehouseSourceId > 0 &&
        status.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    orderNo,
    customerId,
    warehouseSourceId,
    status,
    deliveryDate,
    totalOrdered,
    totalLoaded,
    notes,
  ];
}
