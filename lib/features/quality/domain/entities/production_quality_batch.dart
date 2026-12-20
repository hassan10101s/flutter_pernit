import 'package:equatable/equatable.dart';

/// دفعة إنتاج فعلية (منتج تام) بانتظار الجودة/أخذ عينة.
class ProductionQualityBatch extends Equatable {
  final int id;
  final String batchCode;
  final int productionOrderId;
  final String? productionOrderCode;
  final String? productName;
  final int totalBags;
  final String qcStatus;
  final String sampleStatus;

  const ProductionQualityBatch({
    required this.id,
    required this.batchCode,
    required this.productionOrderId,
    this.productionOrderCode,
    this.productName,
    this.totalBags = 0,
    required this.qcStatus,
    this.sampleStatus = "needs_sample",
  });

  @override
  List<Object?> get props => [
    id,
    batchCode,
    productionOrderId,
    productionOrderCode,
    productName,
    totalBags,
    qcStatus,
    sampleStatus,
  ];
}
