import 'package:equatable/equatable.dart';

import 'raw_material_workflow.dart';

enum RawMaterialEntryStatus {
  arrived('arrived'),
  sampleTaken('sample_taken'),
  labPending('lab_pending'),
  qcPending('qc_pending'),
  approved('approved'),
  rejected('rejected');

  final String apiValue;

  const RawMaterialEntryStatus(this.apiValue);

  static RawMaterialEntryStatus fromApiValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    return RawMaterialEntryStatus.values.firstWhere(
      (status) => status.apiValue == normalized,
      orElse: () => RawMaterialEntryStatus.arrived,
    );
  }

  bool get isClosed {
    return this == RawMaterialEntryStatus.approved ||
        this == RawMaterialEntryStatus.rejected;
  }
}

enum RawMaterialEntryDatePreset { all, last24Hours, yesterday, custom }

enum RawMaterialHandlingMode {
  packaged('packaged'),
  bulk('bulk'),
  unspecified('unspecified');

  final String apiValue;

  const RawMaterialHandlingMode(this.apiValue);

  static RawMaterialHandlingMode fromApiValue(String? value) {
    return RawMaterialHandlingMode.values.firstWhere(
      (mode) => mode.apiValue == value?.trim().toLowerCase(),
      orElse: () => RawMaterialHandlingMode.unspecified,
    );
  }
}

class RawMaterialEntry extends Equatable {
  final int id;
  final String? receiptBatchCode;
  final RawMaterialHandlingMode handlingMode;
  final int? rawMaterialId;
  final int? purchaseOrderDetailId;
  final int? warehouseId;
  final String rawMaterialName;
  final String? supplierName;
  final double quantityFromSupplier;
  final String? unitName;
  final String? warehouseName;
  final int? storageSiloId;
  final String? storageSiloName;
  final RawMaterialEntryStatus status;
  final bool isSampled;
  final bool isLabDone;
  final bool isQcDone;
  final bool isInStock;
  final double? acceptedQuantity;
  final double? rejectedQuantity;
  final double? availableQuantity;
  final double? measuredQuantity;
  final double? measuredQuantityKg;
  final String? measuredImage;
  final String? vehicleNo;
  final String? driverName;
  final String? lotNo;
  final DateTime? expiryDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? measuredAt;
  final DateTime? vehicleArrivedAt;
  final DateTime? warehouseEnteredAt;
  final DateTime? vehicleExitedAt;
  final int? receivedById;
  final String? receivedByName;
  final int? storageRecordedById;
  final String? storageRecordedByName;
  final int? measuredById;
  final String? measuredByName;
  final int? vehicleReleasedById;
  final String? vehicleReleasedByName;
  final int? receivingDurationSeconds;
  final EntryMetadata? metadata;
  bool get partiallyRejected =>
      isQcDone &&
      metadata?.qcHistory.lastOrNull?.qcStatus == 'partial_rejected';
  bool get isBulk => handlingMode == RawMaterialHandlingMode.bulk;
  double get oneTon =>
      unitName?.toLowerCase().startsWith('kg') == true ||
          unitName?.toLowerCase().startsWith('kilogram') == true
      ? 1000
      : 1;
  bool acceptsWeight(double weight) =>
      weight.isFinite &&
      weight > 0 &&
      (partiallyRejected
          ? weight < quantityFromSupplier
          : (weight - quantityFromSupplier).abs() <= oneTon + 1e-9);

  const RawMaterialEntry({
    required this.id,
    this.receiptBatchCode,
    this.handlingMode = RawMaterialHandlingMode.unspecified,
    required this.rawMaterialId,
    required this.purchaseOrderDetailId,
    required this.warehouseId,
    required this.rawMaterialName,
    required this.supplierName,
    required this.quantityFromSupplier,
    required this.unitName,
    required this.warehouseName,
    this.storageSiloId,
    this.storageSiloName,
    required this.status,
    required this.isSampled,
    required this.isLabDone,
    required this.isQcDone,
    required this.isInStock,
    required this.acceptedQuantity,
    required this.rejectedQuantity,
    required this.availableQuantity,
    required this.measuredQuantity,
    this.measuredQuantityKg,
    this.measuredImage,
    required this.vehicleNo,
    required this.driverName,
    required this.lotNo,
    required this.expiryDate,
    required this.createdAt,
    this.updatedAt,
    this.measuredAt,
    this.vehicleArrivedAt,
    this.warehouseEnteredAt,
    this.vehicleExitedAt,
    this.receivedById,
    this.receivedByName,
    this.storageRecordedById,
    this.storageRecordedByName,
    this.measuredById,
    this.measuredByName,
    this.vehicleReleasedById,
    this.vehicleReleasedByName,
    this.receivingDurationSeconds,
    this.metadata,
  });

  String get entryCode {
    final traceCode = receiptBatchCode?.trim();
    if (traceCode != null && traceCode.isNotEmpty) {
      return traceCode;
    }
    final prefix = rawMaterialName.toUpperCase().contains('VITAMIN')
        ? 'PV'
        : 'SB';
    final year = createdAt?.year.toString() ?? DateTime.now().year.toString();
    return '$prefix-$year-${id.toString().padLeft(3, '0')}';
  }

  @override
  List<Object?> get props => [
    id,
    receiptBatchCode,
    handlingMode,
    rawMaterialId,
    purchaseOrderDetailId,
    warehouseId,
    rawMaterialName,
    supplierName,
    quantityFromSupplier,
    unitName,
    warehouseName,
    storageSiloId,
    storageSiloName,
    status,
    isSampled,
    isLabDone,
    isQcDone,
    isInStock,
    acceptedQuantity,
    rejectedQuantity,
    availableQuantity,
    measuredQuantity,
    measuredQuantityKg,
    measuredImage,
    vehicleNo,
    driverName,
    lotNo,
    expiryDate,
    createdAt,
    updatedAt,
    measuredAt,
    vehicleArrivedAt,
    warehouseEnteredAt,
    vehicleExitedAt,
    receivedById,
    receivedByName,
    storageRecordedById,
    storageRecordedByName,
    measuredById,
    measuredByName,
    vehicleReleasedById,
    vehicleReleasedByName,
    receivingDurationSeconds,
    metadata,
  ];
}
