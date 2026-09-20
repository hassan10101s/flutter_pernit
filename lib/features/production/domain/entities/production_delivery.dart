import 'package:equatable/equatable.dart';

class ProductionDelivery extends Equatable {
  final int id;
  final int requirementId;
  final int siloId;
  final String sourceLabel;
  final String deliveredQuantityKg;
  final int? sourceBagCount;
  final String? nominalQuantityKg;
  final bool varianceWarning;
  final DateTime? recordedAt;

  const ProductionDelivery({
    required this.id,
    required this.requirementId,
    required this.siloId,
    required this.sourceLabel,
    required this.deliveredQuantityKg,
    this.sourceBagCount,
    this.nominalQuantityKg,
    this.varianceWarning = false,
    this.recordedAt,
  });

  @override
  List<Object?> get props => [
    id,
    requirementId,
    siloId,
    sourceLabel,
    deliveredQuantityKg,
    sourceBagCount,
    nominalQuantityKg,
    varianceWarning,
    recordedAt,
  ];
}
