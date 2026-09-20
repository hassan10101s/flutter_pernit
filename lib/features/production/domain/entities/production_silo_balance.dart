import 'package:equatable/equatable.dart';

class ProductionSiloBalance extends Equatable {
  final int id;
  final String code;
  final String name;
  final int? rawMaterialId;
  final String availableQuantityKg;

  const ProductionSiloBalance({
    required this.id,
    required this.code,
    required this.name,
    this.rawMaterialId,
    required this.availableQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    rawMaterialId,
    availableQuantityKg,
  ];
}
