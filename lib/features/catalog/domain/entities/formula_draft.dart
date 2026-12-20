import 'package:equatable/equatable.dart';

import 'formula_ingredient_draft.dart';

class FormulaDraft extends Equatable {
  final int productId;
  final String code;
  final String name;
  final String batchSizeKg;
  final List<FormulaIngredientDraft> ingredients;

  const FormulaDraft({
    required this.productId,
    required this.code,
    required this.name,
    required this.batchSizeKg,
    required this.ingredients,
  });

  static String displayPercentage(double quantityKg, double totalKg) =>
      (totalKg > 0 ? quantityKg * 100 / totalKg : 0.0).toStringAsFixed(2);

  bool get hasUniqueMaterials =>
      ingredients.map((item) => item.rawMaterialId).toSet().length ==
      ingredients.length;

  bool get isValid =>
      productId > 0 &&
      code.trim().isNotEmpty &&
      name.trim().isNotEmpty &&
      (double.tryParse(batchSizeKg) ?? 0) > 0 &&
      ingredients.isNotEmpty &&
      ingredients.every((item) => item.isValid) &&
      hasUniqueMaterials;

  @override
  List<Object?> get props => [productId, code, name, batchSizeKg, ingredients];
}
