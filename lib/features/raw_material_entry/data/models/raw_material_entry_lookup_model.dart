import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';

class LookupOptionModel extends LookupOption {
  const LookupOptionModel({
    required super.id,
    required super.label,
    super.subtitle,
    super.metadata,
    super.layers,
  });

  factory LookupOptionModel.rawMaterial(Map<String, dynamic> json) {
    final name = firstString(json, const ['name', 'raw_material_name']);
    final shortCode = firstString(json, const ['short_code', 'code']);
    final baseUnit = firstString(json, const ['base_unit_name', 'unit_name']);
    final category = firstString(json, const ['category_name']);

    return LookupOptionModel(
      id: readInt(json['id']) ?? 0,
      label: joinLabel(shortCode, name ?? 'Raw material'),
      subtitle: _joinSubtitle([category, baseUnit]),
      metadata: _cleanMetadata({
        'shortCode': shortCode,
        'unitName': baseUnit,
        'categoryName': category,
      }),
    );
  }

  factory LookupOptionModel.product(Map<String, dynamic> json) {
    final name = firstString(json, const ['name', 'product_name']);
    final shortCode = firstString(json, const ['short_code', 'code']);
    final baseUnit = firstString(json, const ['base_unit_name', 'unit_name']);

    return LookupOptionModel(
      id: readInt(json['id']) ?? 0,
      label: joinLabel(shortCode, name ?? 'Product'),
      subtitle: baseUnit,
      metadata: _cleanMetadata({'shortCode': shortCode, 'unitName': baseUnit}),
    );
  }

  factory LookupOptionModel.warehouse(Map<String, dynamic> json) {
    return LookupOptionModel(
      id: readInt(json['id']) ?? 0,
      label: firstString(json, const ['name']) ?? 'Warehouse',
      subtitle: firstString(json, const ['location']),
      metadata: {'warehouseType': ?readString(json['warehouse_type'])},
    );
  }

  factory LookupOptionModel.storageSilo(Map<String, dynamic> json) {
    final code = firstString(json, const ['code']);
    final name = firstString(json, const ['name']);
    return LookupOptionModel(
      id: readInt(json['id']) ?? 0,
      label: joinLabel(code, name ?? 'Storage silo'),
      subtitle: firstString(json, const ['warehouse_name']),
      metadata: _cleanMetadata({
        'warehouseId': readString(json['warehouse']),
        'capacity': readString(json['max_capacity_kg']),
        'physical': readString(json['current_quantity_kg']),
        'availableQuantity': readString(json['available_quantity_kg']),
      }),
      layers: [
        for (final row
            in (json['stock_layers'] as List? ?? const []).whereType<Map>())
          (
            id: readInt(row['id']) ?? 0,
            batch: readString(row['receipt_batch_code']),
            material: readString(row['material_name']) ?? '',
            kg: double.tryParse(row['quantity_kg'].toString()) ?? 0,
            eligible: row['eligible'] == true,
            isExpired: row['is_expired'] == true,
            expiry: readString(row['expiry_date']),
          ),
      ],
    );
  }

  factory LookupOptionModel.purchaseOrderDetail(Map<String, dynamic> json) {
    final rawMaterialName = firstString(json, const ['raw_material_name']);
    final supplierName = firstString(json, const ['supplier_name']);
    final unitName = firstString(json, const ['unit_name']);
    final availableQuantity = firstString(json, const [
      'available',
      'available_quantity',
      'remaining_quantity',
    ]);
    final quantity = firstString(json, const ['quantity']);

    return LookupOptionModel(
      id: readInt(json['id']) ?? 0,
      label: joinLabel(
        firstString(json, const ['purchase_order']),
        rawMaterialName ?? 'Purchase order detail',
      ),
      subtitle: _joinSubtitle([
        supplierName,
        if (availableQuantity != null)
          'Available $availableQuantity${unitName == null ? '' : ' $unitName'}'
        else if (quantity != null)
          'Quantity $quantity${unitName == null ? '' : ' $unitName'}',
      ]),
      metadata: _cleanMetadata({
        'rawMaterialId': firstString(json, const ['raw_material']),
        'rawMaterialName': rawMaterialName,
        'supplierName': supplierName,
        'unitName': unitName,
        'availableQuantity': availableQuantity,
      }),
    );
  }

  factory LookupOptionModel.driver(Object value, {required int fallbackIndex}) {
    if (value is Map<String, dynamic>) {
      final name = firstString(value, const [
        'driver_name',
        'name',
        'title',
        'value',
      ]);
      return LookupOptionModel(
        id: readInt(value['id']) ?? _stableId(name, fallbackIndex),
        label: name ?? 'Driver',
      );
    }

    final name = value.toString().trim();
    return LookupOptionModel(
      id: _stableId(name.isEmpty ? null : name, fallbackIndex),
      label: name.isEmpty ? 'Driver' : name,
    );
  }
}

String? _joinSubtitle(List<String?> parts) {
  final cleanParts = [
    for (final part in parts)
      if (part != null && part.trim().isNotEmpty) part.trim(),
  ];
  if (cleanParts.isEmpty) {
    return null;
  }
  return cleanParts.join(' | ');
}

Map<String, String> _cleanMetadata(Map<String, String?> values) {
  return {
    for (final entry in values.entries)
      if (entry.value != null && entry.value!.trim().isNotEmpty)
        entry.key: entry.value!.trim(),
  };
}

int _stableId(String? value, int fallbackIndex) {
  if (value == null || value.isEmpty) {
    return fallbackIndex + 1;
  }

  var hash = 0;
  for (final codeUnit in value.codeUnits) {
    hash = 0x1fffffff & (hash + codeUnit);
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    hash = hash ^ (hash >> 6);
  }
  return hash == 0 ? fallbackIndex + 1 : hash;
}
