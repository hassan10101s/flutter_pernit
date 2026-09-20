import 'package:equatable/equatable.dart';

class EligibleMaterialSource extends Equatable {
  final int id;
  final String sourceType;
  final String label;
  final String rawMaterialName;
  final String receiptBatchCode;
  final String supplierLotNo;
  final String availableQuantityKg;
  final int? availableBags;
  final String handlingMode;

  const EligibleMaterialSource({
    required this.id,
    required this.sourceType,
    required this.label,
    required this.rawMaterialName,
    required this.receiptBatchCode,
    required this.supplierLotNo,
    required this.availableQuantityKg,
    this.availableBags,
    required this.handlingMode,
  });

  bool get canReserve => sourceType != 'bulk_warehouse';

  @override
  List<Object?> get props => [
    id,
    sourceType,
    label,
    rawMaterialName,
    receiptBatchCode,
    supplierLotNo,
    availableQuantityKg,
    availableBags,
    handlingMode,
  ];
}
