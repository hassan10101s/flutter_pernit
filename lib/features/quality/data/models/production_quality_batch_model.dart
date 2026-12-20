import '../../domain/entities/production_quality_batch.dart';

class ProductionQualityBatchModel {
  final int id;
  final String batchCode;
  final int productionOrderId;
  final String? productionOrderCode;
  final String? productName;
  final int totalBags;
  final String qcStatus;
  final String sampleStatus;

  const ProductionQualityBatchModel({
    required this.id,
    required this.batchCode,
    required this.productionOrderId,
    this.productionOrderCode,
    this.productName,
    this.totalBags = 0,
    required this.qcStatus,
    this.sampleStatus = "needs_sample",
  });

  factory ProductionQualityBatchModel.fromJson(Map<String, dynamic> json) {
    return ProductionQualityBatchModel(
      id: _readInt(json['id']) ?? 0,
      batchCode: _readString(json['batch_code']) ?? '',
      productionOrderId: _readInt(json['production_order']) ?? 0,
      productionOrderCode: _display(json['production_order_detail']),
      productName: _display(json['product_detail']),
      totalBags: _readInt(json['total_bags']) ?? 0,
      qcStatus: _readString(json['qc_status']) ?? '',
      sampleStatus: _readString(json['sample_status']) ?? 'needs_sample',
    );
  }

  ProductionQualityBatch toEntity() => ProductionQualityBatch(
    id: id,
    batchCode: batchCode,
    productionOrderId: productionOrderId,
    productionOrderCode: productionOrderCode,
    productName: productName,
    totalBags: totalBags,
    qcStatus: qcStatus,
    sampleStatus: sampleStatus,
  );

  static List<ProductionQualityBatch> listFromJson(List<dynamic> json) {
    return json
        .whereType<Map<String, dynamic>>()
        .map((item) => ProductionQualityBatchModel.fromJson(item).toEntity())
        .toList(growable: false);
  }
}

int? _readInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

String? _readString(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String? _display(Object? value) {
  if (value is! Map) return _readString(value);
  final map = Map<String, dynamic>.from(value);
  for (final key in const ['display_name', 'name', 'code', 'order_no']) {
    final text = _readString(map[key]);
    if (text != null) return text;
  }
  return null;
}
