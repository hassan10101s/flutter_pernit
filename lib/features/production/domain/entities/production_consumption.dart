import 'package:equatable/equatable.dart';

class ProductionConsumption extends Equatable {
  final int id;
  final int requirementId;
  final int siloId;
  final String rawMaterialName;
  final String consumedQuantityKg;
  final int? reversesConsumptionId;
  final bool varianceWarning;
  final DateTime? recordedAt;

  const ProductionConsumption({
    required this.id,
    required this.requirementId,
    required this.siloId,
    required this.rawMaterialName,
    required this.consumedQuantityKg,
    this.reversesConsumptionId,
    this.varianceWarning = false,
    this.recordedAt,
  });

  bool get isReversal => reversesConsumptionId != null;

  @override
  List<Object?> get props => [
    id,
    requirementId,
    siloId,
    rawMaterialName,
    consumedQuantityKg,
    reversesConsumptionId,
    varianceWarning,
    recordedAt,
  ];
}
