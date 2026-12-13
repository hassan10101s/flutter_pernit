import 'package:equatable/equatable.dart';

import 'eligible_material_source.dart';

class MaterialDeliveryDraft extends Equatable {
  final int? requirementId;
  final int siloId;
  final EligibleMaterialSource source;
  final String quantity;
  final String unit;
  final int? bagCount;
  final String? actualQuantity;
  final String? weightImagePath;
  final String? notes;

  const MaterialDeliveryDraft({
    this.requirementId,
    required this.siloId,
    required this.source,
    required this.quantity,
    required this.unit,
    this.bagCount,
    this.actualQuantity,
    this.weightImagePath,
    this.notes,
  });

  bool get isRework => source.sourceType == 'rework_lot';
  bool get isBulk => source.isBulk;

  bool get isValid => (requirementId ?? 0) > 0 && isValidLoad;

  bool get isValidLoad {
    if (siloId <= 0 || (unit != 'kg' && unit != 'ton')) {
      return false;
    }
    if (source.sourceType == 'bulk_storage_silo' &&
        ((source.sourceWarehouseId ?? 0) <= 0 ||
            (source.sourceStorageSiloId ?? 0) <= 0)) {
      return false;
    }
    if (isRework) {
      return (bagCount ?? 0) > 0 &&
          (double.tryParse(actualQuantity ?? '') ?? 0) > 0 &&
          (weightImagePath?.trim().isNotEmpty ?? false);
    }
    return (double.tryParse(quantity) ?? 0) > 0 &&
        (isBulk || (weightImagePath?.trim().isNotEmpty ?? false));
  }

  @override
  List<Object?> get props => [
    requirementId,
    siloId,
    source,
    quantity,
    unit,
    bagCount,
    actualQuantity,
    weightImagePath,
    notes,
  ];
}
