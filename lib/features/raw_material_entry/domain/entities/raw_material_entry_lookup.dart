import 'package:equatable/equatable.dart';

import 'raw_material_entry.dart';

typedef StorageLayer = ({
  int id,
  String? batch,
  String material,
  double kg,
  bool eligible,
  bool isExpired,
  String? expiry,
});

class LookupOption extends Equatable {
  final int id;
  final String label;
  final List<StorageLayer> layers;
  final String? subtitle;
  final Map<String, String> metadata;

  const LookupOption({
    required this.id,
    required this.label,
    this.subtitle,
    this.metadata = const {},
    this.layers = const [],
  });

  String? get rawMaterialName => metadata['rawMaterialName'];

  int? get rawMaterialId => int.tryParse(metadata['rawMaterialId'] ?? '');

  String? get supplierName => metadata['supplierName'];

  String? get unitName => metadata['unitName'];

  String? get availableQuantity => metadata['availableQuantity'];

  @override
  List<Object?> get props => [id, label, subtitle, metadata, layers];
}

class RawMaterialEntryLookups extends Equatable {
  final List<LookupOption> rawMaterials;
  final List<LookupOption> warehouses;
  final List<LookupOption> purchaseOrderDetails;
  final List<LookupOption> drivers;

  const RawMaterialEntryLookups({
    this.rawMaterials = const [],
    this.warehouses = const [],
    this.purchaseOrderDetails = const [],
    this.drivers = const [],
  });

  static const empty = RawMaterialEntryLookups();

  bool get hasRequiredEntryData {
    return rawMaterials.isNotEmpty && warehouses.isNotEmpty;
  }

  @override
  List<Object?> get props => [
    rawMaterials,
    warehouses,
    purchaseOrderDetails,
    drivers,
  ];
}

class RawMaterialEntryDraft extends Equatable {
  final int purchaseOrderDetailId;
  final double quantityFromSupplier;
  final String? vehicleNo;
  final String? driverName;
  final RawMaterialHandlingMode handlingMode;

  const RawMaterialEntryDraft({
    required this.purchaseOrderDetailId,
    required this.quantityFromSupplier,
    required this.vehicleNo,
    required this.driverName,
    this.handlingMode = RawMaterialHandlingMode.packaged,
  });

  bool get isValid {
    return purchaseOrderDetailId > 0 &&
        quantityFromSupplier > 0 &&
        vehicleNo?.trim().isNotEmpty == true &&
        driverName?.trim().isNotEmpty == true &&
        handlingMode != RawMaterialHandlingMode.unspecified;
  }

  @override
  List<Object?> get props => [
    purchaseOrderDetailId,
    quantityFromSupplier,
    vehicleNo,
    driverName,
    handlingMode,
  ];
}

class RawMaterialStorageDraft extends Equatable {
  final int batchId;
  final int warehouseId;
  final int? storageSiloId;
  final String supplierLotNo;
  final DateTime? expiryDate;

  const RawMaterialStorageDraft({
    required this.batchId,
    required this.warehouseId,
    this.storageSiloId,
    required this.supplierLotNo,
    this.expiryDate,
  });

  bool get isValid {
    return batchId > 0 && warehouseId > 0 && supplierLotNo.trim().isNotEmpty;
  }

  @override
  List<Object?> get props => [
    batchId,
    warehouseId,
    storageSiloId,
    supplierLotNo,
    expiryDate,
  ];
}
