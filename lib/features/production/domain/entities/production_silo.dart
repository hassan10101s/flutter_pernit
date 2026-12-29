import 'package:equatable/equatable.dart';

enum MovementType {
  warehouseReceipt,
  consumption,
  consumptionReversal,
  siloTransferOut,
  siloTransferIn,
  warehouseReturn,
  stockAdjustment,
}

enum AdjustmentType { increase, decrease }

enum MassUnit { kg, ton }

class ProductionSilo extends Equatable {
  final int id;
  final String code;
  final String name;
  final int productionLine;
  final int productionWipWarehouse;
  final int? currentRawMaterial;
  final String? rawMaterialName;
  final String? productionLineName;
  final String? warehouseName;
  final bool isShared;
  final String inputUnit;
  final double? maxCapacityKg;
  final List<SiloStockLayer> stockLayers;
  final double? totalQuantityKg;
  final double? consumableQuantityKg;
  double get availableForProductionKg =>
      consumableQuantityKg ?? totalQuantityKg ?? 0;
  final double? totalQuantityTon;
  final String? createdAt;
  final String? updatedAt;

  const ProductionSilo({
    required this.id,
    required this.code,
    required this.name,
    required this.productionLine,
    required this.productionWipWarehouse,
    this.currentRawMaterial,
    this.rawMaterialName,
    this.productionLineName,
    this.warehouseName,
    this.maxCapacityKg,
    this.isShared = false,
    this.inputUnit = "ton",
    this.stockLayers = const [],
    this.totalQuantityKg,
    this.consumableQuantityKg,
    this.totalQuantityTon,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    productionLine,
    productionWipWarehouse,
    currentRawMaterial,
    rawMaterialName,
    productionLineName,
    warehouseName,
    maxCapacityKg,
    isShared,
    inputUnit,
    stockLayers,
    totalQuantityKg,
    consumableQuantityKg,
    totalQuantityTon,
    createdAt,
    updatedAt,
  ];
}

class ProductionSiloDraft {
  final bool isShared;
  final String inputUnit;
  final double? maxCapacityKg;
  final String code;
  final String name;
  final int productionLine;
  final int productionWipWarehouse;

  const ProductionSiloDraft({
    this.isShared = false,
    this.inputUnit = "ton",
    this.maxCapacityKg,
    required this.code,
    required this.name,
    required this.productionLine,
    required this.productionWipWarehouse,
  });
}

class SiloMovement extends Equatable {
  final int id;
  final MovementType movementType;
  final int silo;
  final int? relatedSilo;
  final int? productionOrder;
  final double quantityKg;
  final String? recordedByName;
  final String? recordedAt;
  final String? reason;

  const SiloMovement({
    required this.id,
    required this.movementType,
    required this.silo,
    this.relatedSilo,
    this.productionOrder,
    required this.quantityKg,
    this.recordedByName,
    this.recordedAt,
    this.reason,
  });

  @override
  List<Object?> get props => [
    id,
    movementType,
    silo,
    relatedSilo,
    productionOrder,
    quantityKg,
    recordedByName,
    recordedAt,
    reason,
  ];
}

class SiloStockLayer extends Equatable {
  final int id;
  final int silo;
  final String sourceType;
  final int? receivedRawMaterial;
  final int? reworkLot;
  final String? receiptBatchCode;
  final bool isExpired;
  final String? supplierLotNo;
  final double receivedQuantityKg;
  final double availableQuantityKg;
  final String? receivedAt;
  final bool isLegacy;

  String get recordReference {
    final batch = receiptBatchCode ?? supplierLotNo;
    return batch == null || batch.trim().isEmpty ? '#$id' : '$batch · #$id';
  }

  const SiloStockLayer({
    required this.id,
    required this.silo,
    required this.sourceType,
    this.receivedRawMaterial,
    this.reworkLot,
    this.isExpired = false,
    this.receiptBatchCode,
    this.supplierLotNo,
    required this.receivedQuantityKg,
    required this.availableQuantityKg,
    this.receivedAt,
    required this.isLegacy,
  });

  @override
  List<Object?> get props => [
    id,
    silo,
    sourceType,
    receivedRawMaterial,
    reworkLot,
    isExpired,
    receiptBatchCode,
    supplierLotNo,
    receivedQuantityKg,
    availableQuantityKg,
    receivedAt,
    isLegacy,
  ];
}

class SiloTransferDraft {
  final int destinationSilo;
  final double quantity;
  final MassUnit unit;
  final String reason;

  const SiloTransferDraft({
    required this.destinationSilo,
    required this.quantity,
    required this.unit,
    required this.reason,
  });
}

class SiloWarehouseReturnDraft {
  final String weightImagePath;
  final int warehouse;
  final int? storageSilo;
  final double quantity;
  final MassUnit unit;
  final String? reason;

  const SiloWarehouseReturnDraft({
    required this.warehouse,
    this.storageSilo,
    required this.weightImagePath,
    required this.quantity,
    required this.unit,
    this.reason,
  });
}

class SiloAdjustmentDraft {
  final AdjustmentType type;
  final double quantity;
  final MassUnit unit;
  final String reason;

  const SiloAdjustmentDraft({
    required this.type,
    required this.quantity,
    required this.unit,
    required this.reason,
  });
}
