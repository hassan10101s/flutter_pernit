import 'package:equatable/equatable.dart';

class SalesOrder extends Equatable {
  final int id;
  final String orderNo;
  final int customerId;
  final String customerName;
  final int warehouseSourceId;
  final String? warehouseSourceName;
  final String status;
  final DateTime? deliveryDate;
  final String? totalOrdered;
  final String? totalLoaded;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const SalesOrder({
    required this.id,
    required this.orderNo,
    required this.customerId,
    required this.customerName,
    required this.warehouseSourceId,
    this.warehouseSourceName,
    required this.status,
    this.deliveryDate,
    this.totalOrdered,
    this.totalLoaded,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    orderNo,
    customerId,
    customerName,
    warehouseSourceId,
    warehouseSourceName,
    status,
    deliveryDate,
    totalOrdered,
    totalLoaded,
    notes,
    createdAt,
    updatedAt,
  ];
}
