import 'package:equatable/equatable.dart';

class ProductionMaterial extends Equatable {
  final int id;
  final int productionOrderId;
  final int receivedRawMaterialId;
  final String rawMaterialName;
  final String? quantityTons;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProductionMaterial({
    required this.id,
    required this.productionOrderId,
    required this.receivedRawMaterialId,
    required this.rawMaterialName,
    this.quantityTons,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    productionOrderId,
    receivedRawMaterialId,
    rawMaterialName,
    quantityTons,
    createdAt,
    updatedAt,
  ];
}
