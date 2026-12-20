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
  final int? sourceWarehouseId;
  final int? sourceStorageSiloId;
  final bool isExpired;
  final String? expiryDate;

  /// بيانات وصفية اختيارية يعرضها شحن الصومعة بدل الكود فقط؛ قد لا
  /// يرسلها الخادم لكل أنواع المصادر، والعرض يخفي ما هو غائب.
  final String? supplierName;
  final DateTime? receivedAt;
  final String? warehouseName;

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
    this.sourceWarehouseId,
    this.isExpired = false,
    this.expiryDate,
    this.sourceStorageSiloId,
    this.supplierName,
    this.receivedAt,
    this.warehouseName,
  });

  bool get isBulk =>
      sourceType == 'bulk_storage_silo' || sourceType == 'bulk_warehouse';
  bool get canReserve => !isBulk;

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
    sourceWarehouseId,
    isExpired,
    expiryDate,
    sourceStorageSiloId,
    supplierName,
    receivedAt,
    warehouseName,
  ];
}
