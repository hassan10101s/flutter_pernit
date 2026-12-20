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

  double get percentageTotal => ingredients.fold<double>(
    0,
    (sum, item) {
      final batchKg = double.tryParse(batchSizeKg) ?? 0;
      final ingredientKg = double.tryParse(item.quantityKg ?? '');
      return sum + (ingredientKg != null && batchKg > 0
          ? ingredientKg * 100 / batchKg : double.tryParse(item.percentage) ?? 0);
    },
  );

  /// Percentages to send to the API, one per ingredient.
  ///
  /// The API accepts only `percentage` (max 4 decimal places, ingredients
  /// totalling exactly 100); `planned_quantity_kg` is read-only. When the
  /// user entered a quantity instead, derive the percentage from
  /// `quantityKg / batchSizeKg` and absorb the 4-decimal rounding residual
  /// into the largest ingredient so the total stays exactly 100.
  List<String> get percentages {
    const scale = 10000; // API allows at most 4 decimal places.
    final batchKg = double.tryParse(batchSizeKg) ?? 0;
    final scaled = ingredients.map((item) {
      final ingredientKg = double.tryParse(item.quantityKg ?? '');
      final raw = ingredientKg != null && batchKg > 0
          ? ingredientKg * 100 / batchKg
          : double.tryParse(item.percentage) ?? 0;
      return (raw * scale).round();
    }).toList();
    if (scaled.isNotEmpty && ingredients.every((item) => item.quantityKg != null)) {
      final total = scaled.fold<int>(0, (sum, value) => sum + value);
      final delta = 100 * scale - total;
      if (delta != 0) {
        var largest = 0;
        for (var i = 1; i < scaled.length; i++) {
          if (scaled[i] > scaled[largest]) largest = i;
        }
        scaled[largest] += delta;
      }
    }
    return scaled.map(_formatScaledPercent).toList(growable: false);
  }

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
      hasUniqueMaterials &&
      (percentageTotal - 100).abs() < 0.001;

  @override
  List<Object?> get props => [productId, code, name, batchSizeKg, ingredients];
}

String _formatScaledPercent(int scaled) {
  final sign = scaled < 0 ? '-' : '';
  final absolute = scaled.abs();
  final whole = absolute ~/ 10000;
  final fraction = (absolute % 10000).toString().padRight(4, '0').replaceFirst(
    RegExp(r'0+$'),
    '',
  );
  return fraction.isEmpty ? '$sign$whole' : '$sign$whole.$fraction';
}
