import 'package:equatable/equatable.dart';

class FormulaIngredient extends Equatable {
  final int id;
  final int rawMaterialId;
  final String rawMaterialName;
  final String percentage;
  final String plannedQuantityKg;

  const FormulaIngredient({
    required this.id,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.percentage,
    required this.plannedQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    rawMaterialId,
    rawMaterialName,
    percentage,
    plannedQuantityKg,
  ];
}
