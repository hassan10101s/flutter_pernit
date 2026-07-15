import 'package:equatable/equatable.dart';

import '../../../core/errors/api_result.dart';

class CatalogLookup extends Equatable {
  final int id;
  final String label;
  final String? subtitle;

  const CatalogLookup({required this.id, required this.label, this.subtitle});

  @override
  List<Object?> get props => [id, label, subtitle];
}

class CatalogPage<T> extends Equatable {
  final List<T> items;
  final int count;
  final int page;
  final bool hasMore;

  const CatalogPage({
    required this.items,
    required this.count,
    required this.page,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, count, page, hasMore];
}

class RelationDisplay extends Equatable {
  final int id;
  final String label;
  final String? code;

  const RelationDisplay({required this.id, required this.label, this.code});

  @override
  List<Object?> get props => [id, label, code];
}

class ProductFormulaSummary extends Equatable {
  final int id;
  final String code;
  final String name;
  final int version;
  final String status;
  final bool isDefault;

  const ProductFormulaSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.version,
    required this.status,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [id, code, name, version, status, isDefault];
}

class ProductPackageSpec extends Equatable {
  final int id;
  final int productId;
  final String productName;
  final String name;
  final String packageWeightKg;
  final bool isDefault;
  final bool isActive;

  const ProductPackageSpec({
    required this.id,
    required this.productId,
    required this.productName,
    required this.name,
    required this.packageWeightKg,
    required this.isDefault,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    name,
    packageWeightKg,
    isDefault,
    isActive,
  ];
}

class ProductPackageDraft extends Equatable {
  final int productId;
  final String name;
  final String packageWeightKg;
  final bool isDefault;
  final bool isActive;

  const ProductPackageDraft({
    required this.productId,
    required this.name,
    required this.packageWeightKg,
    this.isDefault = false,
    this.isActive = true,
  });

  bool get isValid =>
      productId > 0 &&
      name.trim().isNotEmpty &&
      (double.tryParse(packageWeightKg) ?? 0) > 0;

  @override
  List<Object?> get props => [
    productId,
    name,
    packageWeightKg,
    isDefault,
    isActive,
  ];
}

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

class FormulaIngredient extends Equatable {
  final int id;
  final int rawMaterialId;
  final String rawMaterialName;
  final String percentage;
  final String plannedQuantityKg;

  const FormulaIngredient({
    required this.id,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.percentage,
    required this.plannedQuantityKg,
  });

  @override
  List<Object?> get props => [
    id,
    rawMaterialId,
    rawMaterialName,
    percentage,
    plannedQuantityKg,
  ];
}

class FormulaIngredientDraft extends Equatable {
  final int rawMaterialId;
  final String rawMaterialName;
  final String percentage;

  const FormulaIngredientDraft({
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.percentage,
  });

  bool get isValid =>
      rawMaterialId > 0 && (double.tryParse(percentage) ?? 0) > 0;

  @override
  List<Object?> get props => [rawMaterialId, rawMaterialName, percentage];
}

class Formula extends Equatable {
  final int id;
  final int? productId;
  final String productName;
  final String code;
  final String name;
  final int version;
  final String batchSizeKg;
  final String status;
  final bool isDefault;
  final int? supersedesId;
  final int? createdById;
  final String? createdByName;
  final int? approvedById;
  final String? approvedByName;
  final DateTime? approvedAt;
  final List<FormulaIngredient> ingredients;
  final DateTime? createdAt;

  const Formula({
    required this.id,
    this.productId,
    this.productName = '',
    required this.code,
    required this.name,
    required this.version,
    required this.batchSizeKg,
    required this.status,
    required this.isDefault,
    this.supersedesId,
    this.createdById,
    this.createdByName,
    this.approvedById,
    this.approvedByName,
    this.approvedAt,
    this.ingredients = const [],
    this.createdAt,
  });

  bool get isDraft => status == 'draft';
  bool get isApproved => status == 'approved';

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    code,
    name,
    version,
    batchSizeKg,
    status,
    isDefault,
    supersedesId,
    createdById,
    createdByName,
    approvedById,
    approvedByName,
    approvedAt,
    ingredients,
    createdAt,
  ];
}

class FormulaDraft extends Equatable {
  final int productId;
  final String code;
  final String name;
  final String batchSizeKg;
  final List<FormulaIngredientDraft> ingredients;

  const FormulaDraft({
    required this.productId,
    required this.code,
    required this.name,
    required this.batchSizeKg,
    required this.ingredients,
  });

  double get percentageTotal => ingredients.fold<double>(
    0,
    (sum, item) => sum + (double.tryParse(item.percentage) ?? 0),
  );

  bool get hasUniqueMaterials =>
      ingredients.map((item) => item.rawMaterialId).toSet().length ==
      ingredients.length;

  bool get isValid =>
      productId > 0 &&
      code.trim().isNotEmpty &&
      name.trim().isNotEmpty &&
      (double.tryParse(batchSizeKg) ?? 0) > 0 &&
      ingredients.isNotEmpty &&
      ingredients.every((item) => item.isValid) &&
      hasUniqueMaterials &&
      (percentageTotal - 100).abs() < 0.00001;

  @override
  List<Object?> get props => [productId, code, name, batchSizeKg, ingredients];
}

class ProductQuery extends Equatable {
  final int page;
  final String? search;
  final String ordering;

  const ProductQuery({this.page = 1, this.search, this.ordering = 'name'});

  @override
  List<Object?> get props => [page, search, ordering];
}

class FormulaQuery extends Equatable {
  final int page;
  final String? search;
  final int? productId;
  final String? status;
  final bool? isDefault;
  final String ordering;

  const FormulaQuery({
    this.page = 1,
    this.search,
    this.productId,
    this.status,
    this.isDefault,
    this.ordering = '-created_at',
  });

  @override
  List<Object?> get props => [
    page,
    search,
    productId,
    status,
    isDefault,
    ordering,
  ];
}

enum CatalogLookupType {
  productCategories,
  units,
  rawMaterials,
  warehouses,
  products,
}

abstract class CatalogRepository {
  Future<ApiResult<CatalogPage<Product>>> loadProducts(ProductQuery query);
  Future<ApiResult<Product>> loadProduct(int id);
  Future<ApiResult<Product>> createProduct(ProductDraft draft);
  Future<ApiResult<Product>> updateProduct(int id, ProductDraft draft);
  Future<ApiResult<bool>> deleteProduct(int id);

  Future<ApiResult<ProductPackageSpec>> createPackage(
    ProductPackageDraft draft,
  );
  Future<ApiResult<ProductPackageSpec>> updatePackage(
    int id,
    ProductPackageDraft draft,
  );
  Future<ApiResult<bool>> deletePackage(int id);

  Future<ApiResult<CatalogPage<Formula>>> loadFormulas(FormulaQuery query);
  Future<ApiResult<Formula>> loadFormula(int id);
  Future<ApiResult<Formula>> createFormula(FormulaDraft draft);
  Future<ApiResult<Formula>> updateFormula(int id, FormulaDraft draft);
  Future<ApiResult<bool>> deleteFormula(int id);
  Future<ApiResult<Formula>> approveFormula(int id);
  Future<ApiResult<Formula>> createFormulaVersion(int id);
  Future<ApiResult<Formula>> setDefaultFormula(int id);

  Future<ApiResult<List<CatalogLookup>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  });
}

class LoadProductsUseCase {
  final CatalogRepository _repository;
  const LoadProductsUseCase(this._repository);
  Future<ApiResult<CatalogPage<Product>>> call(ProductQuery query) =>
      _repository.loadProducts(query);
}

class LoadProductUseCase {
  final CatalogRepository _repository;
  const LoadProductUseCase(this._repository);
  Future<ApiResult<Product>> call(int id) => _repository.loadProduct(id);
}

class SaveProductUseCase {
  final CatalogRepository _repository;
  const SaveProductUseCase(this._repository);
  Future<ApiResult<Product>> call(ProductDraft draft, {int? id}) => id == null
      ? _repository.createProduct(draft)
      : _repository.updateProduct(id, draft);
}

class DeleteProductUseCase {
  final CatalogRepository _repository;
  const DeleteProductUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deleteProduct(id);
}

class SaveProductPackageUseCase {
  final CatalogRepository _repository;
  const SaveProductPackageUseCase(this._repository);
  Future<ApiResult<ProductPackageSpec>> call(
    ProductPackageDraft draft, {
    int? id,
  }) => id == null
      ? _repository.createPackage(draft)
      : _repository.updatePackage(id, draft);
}

class DeleteProductPackageUseCase {
  final CatalogRepository _repository;
  const DeleteProductPackageUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deletePackage(id);
}

class LoadFormulasUseCase {
  final CatalogRepository _repository;
  const LoadFormulasUseCase(this._repository);
  Future<ApiResult<CatalogPage<Formula>>> call(FormulaQuery query) =>
      _repository.loadFormulas(query);
}

class LoadFormulaUseCase {
  final CatalogRepository _repository;
  const LoadFormulaUseCase(this._repository);
  Future<ApiResult<Formula>> call(int id) => _repository.loadFormula(id);
}

class SaveFormulaUseCase {
  final CatalogRepository _repository;
  const SaveFormulaUseCase(this._repository);
  Future<ApiResult<Formula>> call(FormulaDraft draft, {int? id}) => id == null
      ? _repository.createFormula(draft)
      : _repository.updateFormula(id, draft);
}

class DeleteFormulaUseCase {
  final CatalogRepository _repository;
  const DeleteFormulaUseCase(this._repository);
  Future<ApiResult<bool>> call(int id) => _repository.deleteFormula(id);
}

class FormulaActionUseCase {
  final CatalogRepository _repository;
  const FormulaActionUseCase(this._repository);
  Future<ApiResult<Formula>> approve(int id) => _repository.approveFormula(id);
  Future<ApiResult<Formula>> newVersion(int id) =>
      _repository.createFormulaVersion(id);
  Future<ApiResult<Formula>> setDefault(int id) =>
      _repository.setDefaultFormula(id);
}

class SearchCatalogLookupsUseCase {
  final CatalogRepository _repository;
  const SearchCatalogLookupsUseCase(this._repository);
  Future<ApiResult<List<CatalogLookup>>> call(
    CatalogLookupType type, {
    String? search,
  }) => _repository.searchLookups(type, search: search);
}
