import 'package:equatable/equatable.dart';

import 'eligible_material_source.dart';

class MaterialReservationDraft extends Equatable {
  final int requirementId;
  final EligibleMaterialSource source;
  final String quantity;
  final String unit;

  const MaterialReservationDraft({
    required this.requirementId,
    required this.source,
    required this.quantity,
    required this.unit,
  });

  bool get isValid =>
      requirementId > 0 &&
      source.canReserve &&
      (double.tryParse(quantity) ?? 0) > 0 &&
      (unit == 'kg' || unit == 'ton');

  @override
  List<Object?> get props => [requirementId, source, quantity, unit];
}
