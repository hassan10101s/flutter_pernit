import 'package:equatable/equatable.dart';

class ProductionBatchSummary extends Equatable {
  final int id;
  final int? ownerOrder;
  final String? shareKg;
  final String weightKg;
  final String batchCode;
  final int bagCount;
  final String qcStatus;

  const ProductionBatchSummary({
    required this.id,
    this.weightKg = '0',
    this.ownerOrder,
    this.shareKg,
    required this.batchCode,
    required this.bagCount,
    required this.qcStatus,
  });

  @override
  List<Object?> get props => [
    id,
    ownerOrder,
    shareKg,
    weightKg,
    batchCode,
    bagCount,
    qcStatus,
  ];
}
