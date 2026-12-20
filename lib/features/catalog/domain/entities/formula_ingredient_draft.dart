import 'package:equatable/equatable.dart';

class FormulaIngredientDraft extends Equatable {
  final int rawMaterialId;
  final String rawMaterialName;
  final String percentage;
  final String? quantityKg;

  const FormulaIngredientDraft({
    required this.rawMaterialId,
    required this.rawMaterialName,
    this.percentage = "",
    this.quantityKg,
  });

  bool get isValid =>
      rawMaterialId > 0 && (double.tryParse(quantityKg ?? percentage) ?? 0) > 0;

  @override
  List<Object?> get props => [rawMaterialId, rawMaterialName, percentage, quantityKg];
}
