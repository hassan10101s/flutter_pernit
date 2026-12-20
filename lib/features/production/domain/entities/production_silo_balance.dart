import 'package:equatable/equatable.dart';

class ProductionSiloBalance extends Equatable {
  final int id;
  final String physicalKg;
  final String inputUnit;
  final String code;
  final String name;
  final int? rawMaterialId;
  final String availableQuantityKg;

  const ProductionSiloBalance({
    required this.id,
    this.physicalKg = '0',
    this.inputUnit = 'ton',
    required this.code,
    required this.name,
    this.rawMaterialId,
    required this.availableQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    physicalKg,
    inputUnit,
    code,
    name,
    rawMaterialId,
    availableQuantityKg,
  ];
}
