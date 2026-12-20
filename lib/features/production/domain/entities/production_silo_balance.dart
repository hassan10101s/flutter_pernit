import 'package:equatable/equatable.dart';

class ProductionSiloBalance extends Equatable {
  final int id;
  final String physicalKg;
  final bool isExpired;
  final String inputUnit;
  final String code;
  final String name;
  final int? rawMaterialId;
  final String availableQuantityKg;

  const ProductionSiloBalance({
    required this.id,
    this.isExpired = false,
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
    isExpired,
    physicalKg,
    inputUnit,
    code,
    name,
    rawMaterialId,
    availableQuantityKg,
  ];
}
