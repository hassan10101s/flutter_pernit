import 'package:equatable/equatable.dart';

class PurchaseOrderDetail extends Equatable {
  final int id;
  final int purchaseOrderId;
  final int rawMaterialId;
  final String rawMaterialName;
  final int unitId;
  final String unitName;
  final String quantity;
  final String receivedQuantity;
  final String available;
  final String? priceUnit;
  final String? supplierName;
  final bool purchaseOrderIsClosed;

  const PurchaseOrderDetail({
    required this.id,
    required this.purchaseOrderId,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.unitId,
    required this.unitName,
    required this.quantity,
    required this.receivedQuantity,
    required this.available,
    this.priceUnit,
    this.supplierName,
    required this.purchaseOrderIsClosed,
  });

  @override
  List<Object?> get props => [
    id,
    purchaseOrderId,
    rawMaterialId,
    rawMaterialName,
    unitId,
    unitName,
    quantity,
    receivedQuantity,
    available,
    priceUnit,
    supplierName,
    purchaseOrderIsClosed,
  ];
}
