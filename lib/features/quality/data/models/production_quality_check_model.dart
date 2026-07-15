import '../../domain/entities/production_quality_check.dart';

class ProductionQualityCheckModel {
  final int id;
  final String status;
  final String? comments;
  final int receivedProductId;
  final String? productionOrderCode;
  final int? checkedById;
  final String? checkedByName;
  final String createdAtRaw;

  const ProductionQualityCheckModel({
    required this.id,
    required this.status,
    this.comments,
    required this.receivedProductId,
    this.productionOrderCode,
    this.checkedById,
    this.checkedByName,
    required this.createdAtRaw,
  });

  factory ProductionQualityCheckModel.fromJson(Map<String, dynamic> json) {
    final checkedBy = json['checked_by'];
    final checkedByDetail = json['checked_by_detail'];
    final int? checkedById;
    String? checkedByName;
    if (checkedBy is Map<String, dynamic>) {
      checkedById = checkedBy['id'] as int?;
      checkedByName =
          checkedBy['display_name'] as String? ?? checkedBy['name'] as String?;
    } else if (checkedBy is num) {
      checkedById = checkedBy.toInt();
    } else {
      checkedById = null;
    }
    if (checkedByDetail is Map) {
      checkedByName =
          checkedByDetail['display_name'] as String? ?? checkedByName;
    }
    final orderDetail = json['production_order_detail'];
    final orderCode = orderDetail is Map
        ? '${orderDetail['display_name'] ?? orderDetail['code'] ?? ''}'
        : json['production_order_code'] as String?;

    return ProductionQualityCheckModel(
      id: (json['id'] as num).toInt(),
      status:
          json['overall_decision'] as String? ??
          json['status'] as String? ??
          'pending',
      comments: json['comments'] as String?,
      receivedProductId:
          (json['production_order'] as num?)?.toInt() ??
          (json['received_product'] as num?)?.toInt() ??
          0,
      productionOrderCode: orderCode,
      checkedById: checkedById,
      checkedByName: checkedByName,
      createdAtRaw: json['created_at'] as String? ?? '',
    );
  }

  ProductionQualityCheck toEntity() {
    return ProductionQualityCheck(
      id: id,
      status: status,
      comments: comments,
      receivedProductId: receivedProductId,
      productionOrderCode: productionOrderCode,
      checkedById: checkedById,
      checkedByName: checkedByName,
      createdAt: DateTime.tryParse(createdAtRaw) ?? DateTime.now(),
    );
  }

  static List<ProductionQualityCheck> listFromJson(List<dynamic> jsonList) {
    return jsonList
        .map(
          (e) => ProductionQualityCheckModel.fromJson(
            e as Map<String, dynamic>,
          ).toEntity(),
        )
        .toList();
  }
}
