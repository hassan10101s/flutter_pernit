import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/production_line.dart';

class ProductionLineModel extends ProductionLine {
  const ProductionLineModel({
    required super.id,
    required super.lineName,
    super.productionRules,
    super.description,
    super.createdAt,
    super.updatedAt,
  });

  factory ProductionLineModel.fromJson(Map<String, dynamic> json) {
    final rules = json['production_rules'];
    return ProductionLineModel(
      id: readInt(json['id']) ?? 0,
      lineName: readString(json['line_name']) ?? '',
      productionRules: rules is List<dynamic>
          ? rules.map((e) => (e as num).toInt()).toList(growable: false)
          : const [],
      description: readString(json['description']),
      createdAt: readString(json['created_at']),
      updatedAt: readString(json['updated_at']),
    );
  }

  factory ProductionLineModel.fromDraft(ProductionLineDraft draft) {
    return ProductionLineModel(
      id: 0,
      lineName: draft.lineName,
      productionRules: draft.productionRules,
      description: draft.description,
    );
  }

  Map<String, dynamic> toJson() => {
    'line_name': lineName,
    if (productionRules.isNotEmpty) 'production_rules': productionRules,
    if (description != null) 'description': description,
  };
}
