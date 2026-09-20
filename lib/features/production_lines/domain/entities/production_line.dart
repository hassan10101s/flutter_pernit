import 'package:equatable/equatable.dart';

class ProductionLine extends Equatable {
  final int id;
  final String lineName;
  final List<int> productionRules;
  final String? description;
  final String? createdAt;
  final String? updatedAt;

  const ProductionLine({
    required this.id,
    required this.lineName,
    this.productionRules = const [],
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, lineName, productionRules, description, createdAt, updatedAt];
}

class ProductionLineDraft {
  final String lineName;
  final List<int> productionRules;
  final String? description;

  const ProductionLineDraft({
    required this.lineName,
    this.productionRules = const [],
    this.description,
  });
}
