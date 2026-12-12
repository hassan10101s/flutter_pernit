import 'package:equatable/equatable.dart';

class ProductionOrder extends Equatable {
  final int id;
  final String orderNo;
  final String? displayOrderNo;
  final int productId;
  final String? productName;
  final int formulaId;
  final String? formulaName;
  final String totalTons;
  final String status;
  final DateTime? scheduledStart;
  final DateTime? actualStart;
  final DateTime? actualEnd;
  final int? warehouseFinishedGoodsId;
  final String? warehouseFinishedGoodsName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductionOrder({
    required this.id,
    required this.orderNo,
    this.displayOrderNo,
    required this.productId,
    this.productName,
    required this.formulaId,
    this.formulaName,
    required this.totalTons,
    required this.status,
    this.scheduledStart,
    this.actualStart,
    this.actualEnd,
    this.warehouseFinishedGoodsId,
    this.warehouseFinishedGoodsName,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    orderNo,
    displayOrderNo,
    productId,
    productName,
    formulaId,
    formulaName,
    totalTons,
    status,
    scheduledStart,
    actualStart,
    actualEnd,
    warehouseFinishedGoodsId,
    warehouseFinishedGoodsName,
    createdAt,
    updatedAt,
  ];
}
