import 'package:equatable/equatable.dart';

class ProductionRequirement extends Equatable {
  final int id;
  final int rawMaterialId;
  final String rawMaterialName;
  final String requiredQuantityKg;

  const ProductionRequirement({
    required this.id,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.requiredQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    rawMaterialId,
    rawMaterialName,
    requiredQuantityKg,
  ];
}
