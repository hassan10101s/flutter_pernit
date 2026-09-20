import 'package:equatable/equatable.dart';

class ProductDraft extends Equatable {
  final String shortCode;
  final String name;
  final int categoryId;
  final int baseUnitId;
  final int? reworkRawMaterialId;
  final int? reworkWarehouseId;
  final int? wasteWarehouseId;

  const ProductDraft({
    required this.shortCode,
    required this.name,
    required this.categoryId,
    required this.baseUnitId,
    this.reworkRawMaterialId,
    this.reworkWarehouseId,
    this.wasteWarehouseId,
  });

  bool get isValid =>
      shortCode.trim().isNotEmpty &&
      name.trim().isNotEmpty &&
      categoryId > 0 &&
      baseUnitId > 0;

  @override
  List<Object?> get props => [
    shortCode,
    name,
    categoryId,
    baseUnitId,
    reworkRawMaterialId,
    reworkWarehouseId,
    wasteWarehouseId,
  ];
}
