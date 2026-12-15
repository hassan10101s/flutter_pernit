import 'package:equatable/equatable.dart';

import 'relation_display.dart';
import 'product_formula_summary.dart';
import 'product_package_spec.dart';

class Product extends Equatable {
  final int id;
  final String shortCode;
  final String name;
  final int categoryId;
  final RelationDisplay? category;
  final int baseUnitId;
  final RelationDisplay? baseUnit;
  final int? reworkRawMaterialId;
  final RelationDisplay? reworkRawMaterial;
  final int? reworkWarehouseId;
  final RelationDisplay? reworkWarehouse;
  final int? wasteWarehouseId;
  final RelationDisplay? wasteWarehouse;
  final List<ProductFormulaSummary> formulaVersions;
  final List<ProductPackageSpec> packageSpecs;
  final bool productionReady;

  const Product({
    required this.id,
    required this.shortCode,
    required this.name,
    required this.categoryId,
    this.category,
    required this.baseUnitId,
    this.baseUnit,
    this.reworkRawMaterialId,
    this.reworkRawMaterial,
    this.reworkWarehouseId,
    this.reworkWarehouse,
    this.wasteWarehouseId,
    this.wasteWarehouse,
    this.formulaVersions = const [],
    this.packageSpecs = const [],
    required this.productionReady,
  });

  Product copyWith({List<ProductPackageSpec>? packageSpecs}) => Product(
    id: id,
    shortCode: shortCode,
    name: name,
    categoryId: categoryId,
    category: category,
    baseUnitId: baseUnitId,
    baseUnit: baseUnit,
    reworkRawMaterialId: reworkRawMaterialId,
    reworkRawMaterial: reworkRawMaterial,
    reworkWarehouseId: reworkWarehouseId,
    reworkWarehouse: reworkWarehouse,
    wasteWarehouseId: wasteWarehouseId,
    wasteWarehouse: wasteWarehouse,
    formulaVersions: formulaVersions,
    packageSpecs: packageSpecs ?? this.packageSpecs,
    productionReady: productionReady,
  );

  @override
  List<Object?> get props => [
    id,
    shortCode,
    name,
    categoryId,
    category,
    baseUnitId,
    baseUnit,
    reworkRawMaterialId,
    reworkRawMaterial,
    reworkWarehouseId,
    reworkWarehouse,
    wasteWarehouseId,
    wasteWarehouse,
    formulaVersions,
    packageSpecs,
    productionReady,
  ];
}
