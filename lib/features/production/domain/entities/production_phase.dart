import 'package:equatable/equatable.dart';

import 'production_requirement.dart';

class ProductionPhase extends Equatable {
  final int id;
  final int sequence;
  final int formulaId;
  final String formulaCode;
  final int formulaVersion;
  final String plannedInputKg;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<ProductionRequirement> requirements;

  const ProductionPhase({
    required this.id,
    required this.sequence,
    required this.formulaId,
    required this.formulaCode,
    required this.formulaVersion,
    required this.plannedInputKg,
    this.startedAt,
    this.endedAt,
    this.requirements = const [],
  });

  bool get isCurrent => endedAt == null;

  @override
  List<Object?> get props => [
    id,
    sequence,
    formulaId,
    formulaCode,
    formulaVersion,
    plannedInputKg,
    startedAt,
    endedAt,
    requirements,
  ];
}
