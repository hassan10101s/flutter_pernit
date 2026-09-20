import 'package:equatable/equatable.dart';

class FormulaIngredientDraft extends Equatable {
  final int rawMaterialId;
  final String rawMaterialName;
  final String percentage;

  const FormulaIngredientDraft({
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.percentage,
  });

  bool get isValid =>
      rawMaterialId > 0 && (double.tryParse(percentage) ?? 0) > 0;

  @override
  List<Object?> get props => [rawMaterialId, rawMaterialName, percentage];
}
