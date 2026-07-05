import '../../domain/entities/production_order_lookup.dart';

class ProductionOrderLookupModel {
  final int id;
  final String orderNo;
  final String? formulaName;
  final String? status;
  final String? totalTons;
  final int productId;

  const ProductionOrderLookupModel({
    required this.id,
    required this.orderNo,
    this.formulaName,
    this.status,
    this.totalTons,
    this.productId = 0,
  });

  factory ProductionOrderLookupModel.fromJson(Map<String, dynamic> json) {
    final id = _readInt(json, const ['id']) ?? 0;
    return ProductionOrderLookupModel(
      id: id,
      orderNo: _readString(json, 'order_no') ?? id.toString(),
      formulaName: _readString(json, 'formula_name'),
      status: _readString(json, 'status'),
      totalTons: _readString(json, 'total_tons'),
      productId: _readInt(json, const ['product_name', 'product']) ?? 0,
    );
  }

  ProductionOrderLookup toEntity() {
    return ProductionOrderLookup(
      id: id,
      orderNo: orderNo,
      formulaName: formulaName,
      status: status,
      totalTons: totalTons,
      productId: productId,
    );
  }

  static List<ProductionOrderLookup> listFromJson(List<dynamic> json) {
    return json
        .whereType<Map<String, dynamic>>()
        .map((item) => ProductionOrderLookupModel.fromJson(item).toEntity())
        .toList(growable: false);
  }
}

int? _readInt(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return null;
}

String? _readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}
