import '../../../../core/helpers/json_helpers.dart' as json_helpers;
import '../../../../core/pagination/page_payload.dart';
import '../../domain/catalog_domain.dart';

export '../../../../core/pagination/page_payload.dart';

List<Map<String, dynamic>> itemsFromPayload(Object? payload) {
  final source = payload is Map ? payload['results'] : payload;
  if (source is! List) return const [];
  return source
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

Map<String, dynamic> payloadToMap(Object? payload) {
  if (payload is Map) return Map<String, dynamic>.from(payload);
  throw const FormatException('Expected object response');
}

Product productFromJson(Map<String, dynamic> json) {
  return Product(
    id: readInt(json['id']) ?? 0,
    shortCode: readString(json['short_code']),
    name: readString(json['name']),
    categoryId: readInt(json['category']) ?? 0,
    category: relationFromJson(json['category_detail']),
    baseUnitId: readInt(json['base_unit']) ?? 0,
    baseUnit: relationFromJson(json['base_unit_detail']),
    reworkRawMaterialId: readInt(json['rework_raw_material']),
    reworkRawMaterial: relationFromJson(json['rework_raw_material_detail']),
    reworkWarehouseId: readInt(json['rework_warehouse']),
    reworkWarehouse: relationFromJson(json['rework_warehouse_detail']),
    wasteWarehouseId: readInt(json['waste_warehouse']),
    wasteWarehouse: relationFromJson(json['waste_warehouse_detail']),
    formulaVersions: mapsFromJson(json['formula_versions'])
        .map(
          (item) => ProductFormulaSummary(
            id: readInt(item['id']) ?? 0,
            code: readString(item['code']),
            name: readString(item['name']),
            version: readInt(item['version']) ?? 0,
            status: readString(item['status']),
            isDefault: item['is_default'] == true,
          ),
        )
        .toList(growable: false),
    packageSpecs: mapsFromJson(json['package_specs'])
        .map((item) => packageFromJson(item, productFallback: json))
        .toList(growable: false),
    productionReady: json['production_ready'] == true,
  );
}

ProductPackageSpec packageFromJson(
  Map<String, dynamic> json, {
  Map<String, dynamic>? productFallback,
}) {
  return ProductPackageSpec(
    id: readInt(json['id']) ?? 0,
    productId:
        readInt(json['product']) ?? readInt(productFallback?['id']) ?? 0,
    productName: readString(json['product_name']).isNotEmpty
        ? readString(json['product_name'])
        : readString(productFallback?['name']),
    name: readString(json['name']),
    packageWeightKg: readString(json['package_weight_kg']),
    isDefault: json['is_default'] == true,
    isActive: json['is_active'] != false,
  );
}

Formula formulaFromJson(Map<String, dynamic> json) {
  final productRelation = relationFromJson(json['product_detail']);
  return Formula(
    id: readInt(json['id']) ?? 0,
    productId: readInt(json['product']),
    productName:
        productRelation?.label ?? readString(json['product_name']),
    code: readString(json['code']),
    name: readString(json['name']),
    version: readInt(json['version']) ?? 0,
    batchSizeKg: readString(json['batch_size_kg']),
    status: readString(json['status']),
    isDefault: json['is_default'] == true,
    supersedesId: readInt(json['supersedes']),
    createdById: readInt(json['created_by']),
    createdByName: readString(json['created_by_name']),
    approvedById: readInt(json['approved_by']),
    approvedByName: readString(json['approved_by_name']),
    approvedAt: readDate(json['approved_at']),
    ingredients: mapsFromJson(json['ingredients'])
        .map(
          (item) => FormulaIngredient(
            id: readInt(item['id']) ?? 0,
            rawMaterialId: readInt(item['raw_material']) ?? 0,
            rawMaterialName: readString(item['raw_material_name']),
            percentage: readString(item['percentage']),
            plannedQuantityKg: readString(item['planned_quantity_kg']),
          ),
        )
        .toList(growable: false),
    createdAt: readDate(json['created_at']),
  );
}

CatalogLookup lookupFromJson(
  Map<String, dynamic> json,
  CatalogLookupType type,
) {
  final labelKeys = switch (type) {
    CatalogLookupType.productCategories => const ['name', 'category_name'],
    CatalogLookupType.units => const ['name', 'short_code'],
    CatalogLookupType.rawMaterials => const ['name', 'short_code'],
    CatalogLookupType.warehouses => const ['name', 'warehouse_name'],
    CatalogLookupType.products => const ['name', 'short_code'],
  };
  final label = labelKeys
      .map((key) => readString(json[key]))
      .firstWhere((value) => value.isNotEmpty, orElse: () => '');
  final code = readString(json['short_code']);
  return CatalogLookup(
    id: readInt(json['id']) ?? 0,
    label: label,
    subtitle: code.isEmpty || code == label ? null : code,
  );
}

RelationDisplay? relationFromJson(Object? value) {
  if (value is! Map) return null;
  final json = Map<String, dynamic>.from(value);
  return RelationDisplay(
    id: readInt(json['id']) ?? 0,
    label: readString(json['display_name']).isNotEmpty
        ? readString(json['display_name'])
        : readString(json['label']).isNotEmpty
            ? readString(json['label'])
            : readString(json['name']),
    code: readString(json['code'] ?? json['short_code']),
  );
}

Map<String, dynamic> productPayload(ProductDraft draft) => {
      'short_code': draft.shortCode.trim(),
      'name': draft.name.trim(),
      'category': draft.categoryId,
      'base_unit': draft.baseUnitId,
      'rework_raw_material': draft.reworkRawMaterialId,
      'rework_warehouse': draft.reworkWarehouseId,
      'waste_warehouse': draft.wasteWarehouseId,
    };

Map<String, dynamic> packagePayload(ProductPackageDraft draft) => {
      'product': draft.productId,
      'name': draft.name.trim(),
      'package_weight_kg': draft.packageWeightKg.trim(),
      'is_default': draft.isDefault,
      'is_active': draft.isActive,
    };

Map<String, dynamic> formulaPayload(FormulaDraft draft) => {
      'product': draft.productId,
      'code': draft.code.trim(),
      'name': draft.name.trim(),
      'batch_size_kg': draft.batchSizeKg.trim(),
      'ingredients': draft.ingredients
          .map(
            (item) => {
              'raw_material_id': item.rawMaterialId,
              'percentage': item.percentage.trim(),
            },
          )
          .toList(growable: false),
    };

List<Map<String, dynamic>> mapsFromJson(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

int? readInt(Object? value) => json_helpers.readInt(value);

String readString(Object? value) => value?.toString().trim() ?? '';

DateTime? readDate(Object? value) => json_helpers.readDate(value);
