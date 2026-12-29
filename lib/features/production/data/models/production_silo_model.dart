import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/production_silo.dart';

class ProductionSiloModel extends ProductionSilo {
  const ProductionSiloModel({
    required super.id,
    required super.code,
    required super.name,
    required super.productionLine,
    required super.productionWipWarehouse,
    super.currentRawMaterial,
    super.rawMaterialName,
    super.productionLineName,
    super.warehouseName,
    super.maxCapacityKg,
    super.isShared,
    super.inputUnit,
    super.stockLayers,
    super.totalQuantityKg,
    super.consumableQuantityKg,
    super.totalQuantityTon,
    super.createdAt,
    super.updatedAt,
  });

  factory ProductionSiloModel.fromJson(Map<String, dynamic> json) {
    return ProductionSiloModel(
      id: readInt(json['id']) ?? 0,
      code: readString(json['code']) ?? '',
      name: readString(json['name']) ?? '',
      productionLine: readInt(json['production_line']) ?? 0,
      productionWipWarehouse: readInt(json['production_wip_warehouse']) ?? 0,
      currentRawMaterial: readInt(json['current_raw_material']),
      rawMaterialName: readString(
        (json['current_raw_material_detail'] as Map?)?['name'],
      ),
      productionLineName: readString(
        (json['production_line_detail'] as Map?)?['name'],
      ),
      warehouseName: readString((json['warehouse_detail'] as Map?)?['name']),
      maxCapacityKg: readDouble(json['max_capacity_kg']),
      isShared: json['is_shared'] == true,
      inputUnit: readString(json['input_unit']) ?? 'ton',
      stockLayers: List.unmodifiable(
        listFromPayload(json['stock_layers']).map(SiloStockLayerModel.fromJson),
      ),
      totalQuantityKg: readDouble(json['total_quantity_kg']),
      consumableQuantityKg: readDouble(json['consumable_quantity_kg']),
      totalQuantityTon: readDouble(json['total_quantity_ton']),
      createdAt: readString(json['created_at']),
      updatedAt: readString(json['updated_at']),
    );
  }

  factory ProductionSiloModel.fromDraft(ProductionSiloDraft draft) {
    return ProductionSiloModel(
      id: 0,
      code: draft.code,
      maxCapacityKg: draft.maxCapacityKg,
      isShared: draft.isShared,
      inputUnit: draft.inputUnit,
      name: draft.name,
      productionLine: draft.productionLine,
      productionWipWarehouse: draft.productionWipWarehouse,
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'is_shared': isShared,
    'input_unit': inputUnit,
    'production_line': productionLine,
    'production_wip_warehouse': productionWipWarehouse,
    if (maxCapacityKg != null) 'max_capacity_kg': maxCapacityKg,
  };
}

class SiloMovementModel extends SiloMovement {
  const SiloMovementModel({
    required super.id,
    required super.movementType,
    required super.silo,
    super.relatedSilo,
    super.productionOrder,
    required super.quantityKg,
    super.recordedByName,
    super.recordedAt,
    super.reason,
  });

  factory SiloMovementModel.fromJson(Map<String, dynamic> json) {
    return SiloMovementModel(
      id: readInt(json['id']) ?? 0,
      movementType: _parseMovementType(readString(json['movement_type'])),
      silo: readInt(json['silo']) ?? 0,
      relatedSilo: readInt(json['related_silo']),
      productionOrder: readInt(json['production_order']),
      quantityKg: readDouble(json['quantity_kg']) ?? 0,
      recordedByName: readString(json['recorded_by_name']),
      recordedAt: readString(json['recorded_at']),
      reason: readString(json['reason']),
    );
  }

  static MovementType _parseMovementType(String? value) {
    return switch (value) {
      'warehouse_receipt' => MovementType.warehouseReceipt,
      'consumption' => MovementType.consumption,
      'consumption_reversal' => MovementType.consumptionReversal,
      'silo_transfer_out' => MovementType.siloTransferOut,
      'silo_transfer_in' => MovementType.siloTransferIn,
      'warehouse_return' => MovementType.warehouseReturn,
      'stock_adjustment' => MovementType.stockAdjustment,
      _ => MovementType.warehouseReceipt,
    };
  }
}

class SiloStockLayerModel extends SiloStockLayer {
  const SiloStockLayerModel({
    required super.id,
    required super.silo,
    required super.sourceType,
    super.receivedRawMaterial,
    super.reworkLot,
    super.isExpired,
    super.receiptBatchCode,
    super.supplierLotNo,
    required super.receivedQuantityKg,
    required super.availableQuantityKg,
    super.receivedAt,
    required super.isLegacy,
  });

  factory SiloStockLayerModel.fromJson(Map<String, dynamic> json) {
    return SiloStockLayerModel(
      id: readInt(json['id']) ?? 0,
      silo: readInt(json['silo']) ?? 0,
      sourceType: readString(json['source_type']) ?? '',
      receivedRawMaterial: readInt(json['received_raw_material']),
      reworkLot: readInt(json['rework_lot']),
      isExpired: readBool(json['is_expired']),
      receiptBatchCode: readString(json['receipt_batch_code']),
      supplierLotNo: readString(json['supplier_lot_no']),
      receivedQuantityKg: readDouble(json['received_quantity_kg']) ?? 0,
      availableQuantityKg: readDouble(json['available_quantity_kg']) ?? 0,
      receivedAt: readString(json['received_at']),
      isLegacy: readBool(json['is_legacy']),
    );
  }
}
