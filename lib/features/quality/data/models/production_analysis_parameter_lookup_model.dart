import '../../domain/entities/production_analysis_parameter_lookup.dart';

class ProductionAnalysisParameterLookupModel {
  final int id;
  final String parameterName;
  final int productId;
  final String? normalMin;
  final String? normalMax;
  final bool isPhysical;

  const ProductionAnalysisParameterLookupModel({
    required this.id,
    required this.parameterName,
    required this.productId,
    this.normalMin,
    this.normalMax,
    this.isPhysical = false,
  });

  factory ProductionAnalysisParameterLookupModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final id = _readInt(json, const ['id']) ?? 0;
    return ProductionAnalysisParameterLookupModel(
      id: id,
      parameterName:
          _readString(json, 'parameter_name') ??
          _readString(json, 'physical_parameter_name') ??
          _readString(json, 'name') ??
          id.toString(),
      productId: _readInt(json, const ['product', 'product_name']) ?? 0,
      normalMin: _readString(json, 'normal_min'),
      normalMax: _readString(json, 'normal_max'),
      isPhysical: json['_is_physical'] == true,
    );
  }

  ProductionAnalysisParameterLookup toEntity() {
    return ProductionAnalysisParameterLookup(
      id: id,
      parameterName: parameterName,
      productId: productId,
      normalMin: normalMin,
      normalMax: normalMax,
      isPhysical: isPhysical,
    );
  }

  static List<ProductionAnalysisParameterLookup> listFromJson(
    List<dynamic> json,
  ) {
    return json
        .whereType<Map<String, dynamic>>()
        .map(
          (item) =>
              ProductionAnalysisParameterLookupModel.fromJson(item).toEntity(),
        )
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
