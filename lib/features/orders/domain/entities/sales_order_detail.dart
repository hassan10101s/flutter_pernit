import 'package:equatable/equatable.dart';

class SalesOrderDetail extends Equatable {
  final int id;
  final int salesOrderId;
  final int productId;
  final String productName;
  final String quantity;
  final String loadedQuantity;
  final String? priceUnit;

  const SalesOrderDetail({
    required this.id,
    required this.salesOrderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.loadedQuantity,
    this.priceUnit,
  });

  @override
  List<Object?> get props => [
    id,
    salesOrderId,
    productId,
    productName,
    quantity,
    loadedQuantity,
    priceUnit,
  ];
}
