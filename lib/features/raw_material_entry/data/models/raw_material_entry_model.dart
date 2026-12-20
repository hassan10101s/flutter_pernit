import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_workflow.dart';

class RawMaterialEntryModel extends RawMaterialEntry {
  const RawMaterialEntryModel({
    required super.id,
    super.receiptBatchCode,
    super.handlingMode,
    required super.rawMaterialId,
    required super.purchaseOrderDetailId,
    required super.warehouseId,
    required super.rawMaterialName,
    required super.supplierName,
    required super.quantityFromSupplier,
    required super.unitName,
    required super.warehouseName,
    super.storageSiloId,
    super.storageSiloName,
    required super.status,
    required super.isSampled,
    required super.isLabDone,
    required super.isQcDone,
    required super.isInStock,
    required super.acceptedQuantity,
    required super.rejectedQuantity,
    required super.availableQuantity,
    required super.measuredQuantity,
    super.measuredQuantityKg,
    super.measuredImage,
    required super.vehicleNo,
    required super.driverName,
    required super.lotNo,
    required super.expiryDate,
    required super.createdAt,
    super.updatedAt,
    super.measuredAt,
    super.vehicleArrivedAt,
    super.warehouseEnteredAt,
    super.vehicleExitedAt,
    super.receivedById,
    super.receivedByName,
    super.storageRecordedById,
    super.storageRecordedByName,
    super.measuredById,
    super.measuredByName,
    super.vehicleReleasedById,
    super.vehicleReleasedByName,
    super.receivingDurationSeconds,
    super.metadata,
  });

  factory RawMaterialEntryModel.fromJson(Map<String, dynamic> json) {
    final rawMaterialName =
        readString(json['raw_material_name']) ??
        readString(json['raw_material']) ??
        'Raw material';

    return RawMaterialEntryModel(
      id: readInt(json['id']) ?? 0,
      receiptBatchCode: readString(json['receipt_batch_code']),
      handlingMode: RawMaterialHandlingMode.fromApiValue(
        readString(json['handling_mode']),
      ),
      rawMaterialId: readInt(json['raw_material']),
      purchaseOrderDetailId: readInt(
        json['purchase_order'] ?? json['purchase_order_detail'],
      ),
      warehouseId: readInt(json['warehouse']),
      rawMaterialName: rawMaterialName,
      supplierName: readString(json['supplier_name']),
      quantityFromSupplier: readDouble(json['quantity_from_supplier']) ?? 0,
      unitName:
          readString(json['entered_unit'])?.toLowerCase() ??
          readString(json['unit_name']),
      warehouseName: readString(json['warehouse_name']),
      storageSiloId:
          readInt(json['storage_silo']) ??
          readInt(readMap(json['storage_silo_detail'])['id']),
      storageSiloName: readString(readMap(json['storage_silo_detail'])['name']),
      status: RawMaterialEntryStatus.fromApiValue(readString(json['status'])),
      isSampled: readBool(json['is_sampled']),
      isLabDone: readBool(json['is_lab_done']),
      isQcDone: readBool(json['is_qc_done']),
      isInStock: readBool(json['is_in_stock']),
      acceptedQuantity: readDouble(json['accepted_quantity']),
      rejectedQuantity: readDouble(json['rejected_quantity']),
      availableQuantity: readDouble(json['available_quantity']),
      measuredQuantity: readDouble(json['measured_quantity']),
      measuredQuantityKg: readDouble(json['measured_quantity_kg']),
      measuredImage: readString(json['measured_image']),
      vehicleNo: readString(json['vehicle_no']),
      driverName: readString(json['driver_name']),
      lotNo: readString(json['supplier_lot_no'] ?? json['lot_no']),
      expiryDate: readDate(json['expiry_date']),
      createdAt: readDate(json['created_at']),
      updatedAt: readDate(json['updated_at']),
      measuredAt: readDate(json['measured_at']),
      vehicleArrivedAt: readDate(json['vehicle_arrived_at']),
      warehouseEnteredAt: readDate(json['warehouse_entered_at']),
      vehicleExitedAt: readDate(json['vehicle_exited_at']),
      receivedById: readInt(json['received_by']),
      receivedByName: readString(json['received_by_name']),
      storageRecordedById: readInt(json['storage_recorded_by']),
      storageRecordedByName: readString(json['storage_recorded_by_name']),
      measuredById: readInt(json['measured_by']),
      measuredByName: readString(json['measured_by_name']),
      vehicleReleasedById: readInt(json['vehicle_released_by']),
      vehicleReleasedByName: readString(json['vehicle_released_by_name']),
      receivingDurationSeconds: readInt(json['receiving_duration_seconds']),
      metadata: _parseMetadata({
        ...readMap(json['metadata']),
        if (json['qc_history'] != null) 'qc_history': json['qc_history'],
      }),
    );
  }

  RawMaterialEntry toEntity() {
    return RawMaterialEntry(
      id: id,
      receiptBatchCode: receiptBatchCode,
      handlingMode: handlingMode,
      rawMaterialId: rawMaterialId,
      purchaseOrderDetailId: purchaseOrderDetailId,
      warehouseId: warehouseId,
      rawMaterialName: rawMaterialName,
      supplierName: supplierName,
      quantityFromSupplier: quantityFromSupplier,
      unitName: unitName,
      warehouseName: warehouseName,
      storageSiloId: storageSiloId,
      storageSiloName: storageSiloName,
      status: status,
      isSampled: isSampled,
      isLabDone: isLabDone,
      isQcDone: isQcDone,
      isInStock: isInStock,
      acceptedQuantity: acceptedQuantity,
      rejectedQuantity: rejectedQuantity,
      availableQuantity: availableQuantity,
      measuredQuantity: measuredQuantity,
      measuredQuantityKg: measuredQuantityKg,
      measuredImage: measuredImage,
      vehicleNo: vehicleNo,
      driverName: driverName,
      lotNo: lotNo,
      expiryDate: expiryDate,
      createdAt: createdAt,
      updatedAt: updatedAt,
      measuredAt: measuredAt,
      vehicleArrivedAt: vehicleArrivedAt,
      warehouseEnteredAt: warehouseEnteredAt,
      vehicleExitedAt: vehicleExitedAt,
      receivedById: receivedById,
      receivedByName: receivedByName,
      storageRecordedById: storageRecordedById,
      storageRecordedByName: storageRecordedByName,
      measuredById: measuredById,
      measuredByName: measuredByName,
      vehicleReleasedById: vehicleReleasedById,
      vehicleReleasedByName: vehicleReleasedByName,
      receivingDurationSeconds: receivingDurationSeconds,
      metadata: metadata,
    );
  }
}

EntryMetadata? _parseMetadata(Map<String, dynamic>? json) {
  if (json == null || json.isEmpty) return null;

  final samplingHistory = <SamplingRecord>[];
  final samplingJson = readList(json['sampling_history']);
  for (final item in samplingJson) {
    if (item is Map<String, dynamic>) {
      final takenAt =
          readDate(item['taken_at']) ??
          readDate(item['created_at']) ??
          readDate(item['updated_at']);
      if (takenAt == null) continue;
      final actor = item['sampled_by'] ?? item['taken_by'];
      final actorId = switch (actor) {
        num value => value.toInt(),
        Map<String, dynamic> value => readInt(value['id']),
        _ => null,
      };
      samplingHistory.add(
        SamplingRecord(
          id: readInt(item['id']) ?? 0,
          takenById: actorId,
          takenBy:
              readString(item['sampled_by_name']) ??
              readString(item['taken_by_name']) ??
              '-',
          takenAt: takenAt,
          sampleNo: readString(item['sample_no']) ?? '-',
        ),
      );
    }
  }

  final qcHistory = <QcRecord>[];
  final qcJson = readList(json['qc_history']);
  for (final item in qcJson) {
    if (item is Map<String, dynamic>) {
      final timestamp =
          readDate(item['timestamp']) ??
          readDate(item['checked_at']) ??
          readDate(item['created_at']) ??
          readDate(item['updated_at']);
      if (timestamp == null) continue;
      qcHistory.add(
        QcRecord(
          qcId: readInt(item['qc_id']) ?? 0,
          checkedByName: readString(item['checked_by_name']) ?? '-',
          qcStatus: readString(item['qc_status'] ?? item['status']) ?? '-',
          timestamp: timestamp,
          comments: readString(item['comments']),
        ),
      );
    }
  }

  if (samplingHistory.isEmpty && qcHistory.isEmpty) return null;

  return EntryMetadata(samplingHistory: samplingHistory, qcHistory: qcHistory);
}
