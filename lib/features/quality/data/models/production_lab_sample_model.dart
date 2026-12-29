import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/production_lab_sample.dart';

class ProductionLabSampleModel {
  final Map<String, ProductionEvent> events;
  final int? productId;
  final String? productName;
  final String? lineName;
  final bool isLineSample;
  final int id;
  final int productionOrderId;
  final int? finishedGoodsBatchId;
  final String? batchCode;
  final String? productionOrderCode;
  final String? quantityTaken;
  final String status;
  final int? takenById;
  final String? takenByName;
  final String? takenAtRaw;
  final String createdAtRaw;

  const ProductionLabSampleModel({
    this.events = const {},
    this.productId,
    this.productName,
    this.lineName,
    this.isLineSample = false,
    required this.id,
    required this.productionOrderId,
    this.finishedGoodsBatchId,
    this.batchCode,
    this.productionOrderCode,
    this.quantityTaken,
    required this.status,
    this.takenById,
    this.takenByName,
    this.takenAtRaw,
    required this.createdAtRaw,
  });

  factory ProductionLabSampleModel.fromJson(Map<String, dynamic> json) {
    final order = json['production_order'];
    final int orderId;
    String? orderCode;
    if (order is Map<String, dynamic>) {
      orderId = readInt(order['id']) ?? 0;
    } else {
      orderId = readInt(order) ?? 0;
    }
    orderCode =
        json['production_order_no'] as String? ??
        json['production_order_code'] as String?;

    final takenBy = json['sampled_by'] ?? json['taken_by'];
    final int? takenById;
    String? takenByName;
    if (takenBy is Map<String, dynamic>) {
      takenById = readInt(takenBy['id']);
      takenByName =
          takenBy['display_name'] as String? ?? takenBy['name'] as String?;
    } else if (takenBy is num) {
      takenById = takenBy.toInt();
    } else {
      takenById = null;
    }

    final events = <String, ProductionEvent>{};
    final stages = json['stage_events'];
    if (stages is Map) {
      for (final entry in stages.entries) {
        final v = entry.value;
        if (v is! Map) continue;
        final at = DateTime.tryParse('${v["at"]}');
        if (at != null) {
          events[entry.key.toString()] = (
            at: at,
            by: v['by']?.toString(),
            decision: v['decision']?.toString(),
            disposition: v['disposition']?.toString(),
          );
        }
      }
    }
    final orderDetail = json['production_order_detail'];
    final product = orderDetail is Map ? orderDetail['product'] : null;
    final line = orderDetail is Map ? orderDetail['production_line'] : null;
    return ProductionLabSampleModel(
      events: events,
      productId: product is Map ? readInt(product['id']) : null,
      productName: product is Map ? product['name']?.toString() : null,
      lineName: line is Map ? line['name']?.toString() : null,
      isLineSample: json['is_line_sample'] == true,
      id:
          readInt(json['id']) ??
          (throw const FormatException('Invalid sample id')),
      productionOrderId: orderId,
      finishedGoodsBatchId: readInt(json['finished_goods_batch'], ['id']),
      batchCode: json["batch_code"] as String?,
      productionOrderCode: orderCode,
      quantityTaken: readString(json['quantity_taken']),
      status: json['status'] as String? ?? 'pending',
      takenById: takenById,
      takenByName:
          json['sampled_by_name'] as String? ??
          json['taken_by_name'] as String? ??
          takenByName,
      takenAtRaw: json['sampled_at'] as String? ?? json['taken_at'] as String?,
      createdAtRaw: json['created_at'] as String? ?? '',
    );
  }

  ProductionLabSample toEntity() {
    return ProductionLabSample(
      events: events,
      productId: productId,
      productName: productName,
      lineName: lineName,
      isLineSample: isLineSample,
      id: id,
      productionOrderId: productionOrderId,
      finishedGoodsBatchId: finishedGoodsBatchId,
      batchCode: batchCode,
      productionOrderCode: productionOrderCode,
      quantityTaken: quantityTaken,
      status: status,
      takenById: takenById,
      takenByName: takenByName,
      takenAt: takenAtRaw != null ? DateTime.tryParse(takenAtRaw!) : null,
      createdAt: DateTime.tryParse(createdAtRaw) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'production_order': productionOrderId,
      if (quantityTaken != null && quantityTaken!.trim().isNotEmpty)
        'quantity_taken': quantityTaken!.trim(),
    };
  }

  static List<ProductionLabSample> listFromJson(List<dynamic> jsonList) {
    return jsonList
        .map(
          (e) => ProductionLabSampleModel.fromJson(
            e as Map<String, dynamic>,
          ).toEntity(),
        )
        .toList();
  }
}
