import 'package:equatable/equatable.dart';

class ProductionBatchSummary extends Equatable {
  final int id;
  final String batchCode;
  final int bagCount;
  final String qcStatus;

  const ProductionBatchSummary({
    required this.id,
    required this.batchCode,
    required this.bagCount,
    required this.qcStatus,
  });

  @override
  List<Object?> get props => [id, batchCode, bagCount, qcStatus];
}
