import 'package:equatable/equatable.dart';

class MaterialConsumptionDraft extends Equatable {
  final int requirementId;
  final int siloId;
  final String quantity;
  final String unit;
  final String? notes;

  const MaterialConsumptionDraft({
    required this.requirementId,
    required this.siloId,
    required this.quantity,
    required this.unit,
    this.notes,
  });

  bool get isValid =>
      requirementId > 0 &&
      siloId > 0 &&
      (double.tryParse(quantity) ?? 0) > 0 &&
      (unit == 'kg' || unit == 'ton');

  @override
  List<Object?> get props => [requirementId, siloId, quantity, unit, notes];
}
