import 'package:equatable/equatable.dart';

enum InventoryMovementType {
  inbound('in'),
  outbound('out');

  final String apiValue;

  const InventoryMovementType(this.apiValue);

  static InventoryMovementType fromApi(String? value) {
    return switch (value) {
      'out' => InventoryMovementType.outbound,
      _ => InventoryMovementType.inbound,
    };
  }
}

class RawMaterialStockItem extends Equatable {
  final int id;
  final int rawMaterialId;
  final String rawMaterialName;
  final int warehouseId;
  final String warehouseName;
  final double quantity;
  final double reservedQuantity;
  final double? available;
  final String? unitName;

  const RawMaterialStockItem({
    required this.id,
    required this.rawMaterialId,
    required this.rawMaterialName,
    required this.warehouseId,
    required this.warehouseName,
    required this.quantity,
    required this.reservedQuantity,
    this.available,
    required this.unitName,
  });

  double get availableQuantity => available ?? quantity - reservedQuantity;

  @override
  List<Object?> get props => [
    id,
    rawMaterialId,
    rawMaterialName,
    warehouseId,
    warehouseName,
    quantity,
    reservedQuantity,
    available,
    unitName,
  ];
}

class RawMaterialStockPage extends Equatable {
  final List<RawMaterialStockItem> items;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const RawMaterialStockPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [items, totalCount, page, hasNextPage];
}

class RawMaterialStockMovement extends Equatable {
  final int id;
  final int inventoryRawMaterialId;
  final String rawMaterialName;
  final InventoryMovementType moveType;
  final double quantity;
  final String? unitName;
  final String? referenceType;
  final String? referenceId;
  final String? userName;
  final DateTime? createdAt;

  const RawMaterialStockMovement({
    required this.id,
    required this.inventoryRawMaterialId,
    required this.rawMaterialName,
    required this.moveType,
    required this.quantity,
    this.unitName,
    this.referenceType,
    this.referenceId,
    this.userName,
    this.createdAt,
  });

  bool get isManual => referenceType == null || referenceType!.trim().isEmpty;

  @override
  List<Object?> get props => [
    id,
    inventoryRawMaterialId,
    rawMaterialName,
    moveType,
    quantity,
    unitName,
    referenceType,
    referenceId,
    userName,
    createdAt,
  ];
}

class RawMaterialStockMovementPage extends Equatable {
  final List<RawMaterialStockMovement> items;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const RawMaterialStockMovementPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [items, totalCount, page, hasNextPage];
}

class RawMaterialStockMovementDraft extends Equatable {
  final int inventoryRawMaterialId;
  final InventoryMovementType moveType;
  final double quantity;

  const RawMaterialStockMovementDraft({
    required this.inventoryRawMaterialId,
    required this.moveType,
    required this.quantity,
  });

  bool get isValid => inventoryRawMaterialId > 0 && quantity > 0;

  @override
  List<Object?> get props => [inventoryRawMaterialId, moveType, quantity];
}

class ProductStockItem extends Equatable {
  final int id;
  final int productId;
  final String productName;
  final int warehouseId;
  final String warehouseName;
  final double quantity;
  final double reservedQuantity;
  final double? available;
  final String? unitName;

  const ProductStockItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.warehouseId,
    required this.warehouseName,
    required this.quantity,
    required this.reservedQuantity,
    this.available,
    required this.unitName,
  });

  double get availableQuantity => available ?? quantity - reservedQuantity;

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    warehouseId,
    warehouseName,
    quantity,
    reservedQuantity,
    available,
    unitName,
  ];
}

class ProductStockPage extends Equatable {
  final List<ProductStockItem> items;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const ProductStockPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [items, totalCount, page, hasNextPage];
}

class ProductStockMovement extends Equatable {
  final int id;
  final int inventoryProductId;
  final String productName;
  final String? warehouseName;
  final InventoryMovementType moveType;
  final double quantity;
  final String? unitName;
  final String? referenceType;
  final String? referenceId;
  final String? userName;
  final DateTime? createdAt;

  const ProductStockMovement({
    required this.id,
    required this.inventoryProductId,
    required this.productName,
    this.warehouseName,
    required this.moveType,
    required this.quantity,
    this.unitName,
    this.referenceType,
    this.referenceId,
    this.userName,
    this.createdAt,
  });

  bool get isManual => referenceType == 'manual_inventory';

  @override
  List<Object?> get props => [
    id,
    inventoryProductId,
    productName,
    warehouseName,
    moveType,
    quantity,
    unitName,
    referenceType,
    referenceId,
    userName,
    createdAt,
  ];
}

class ProductStockMovementPage extends Equatable {
  final List<ProductStockMovement> items;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const ProductStockMovementPage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [items, totalCount, page, hasNextPage];
}

class ProductStockMovementDraft extends Equatable {
  final int inventoryProductId;
  final InventoryMovementType moveType;
  final double quantity;

  const ProductStockMovementDraft({
    required this.inventoryProductId,
    required this.moveType,
    required this.quantity,
  });

  bool get isValid => inventoryProductId > 0 && quantity > 0;

  @override
  List<Object?> get props => [inventoryProductId, moveType, quantity];
}

class ProductStockDraft extends Equatable {
  final int productId;
  final int warehouseId;
  final double quantity;

  const ProductStockDraft({
    required this.productId,
    required this.warehouseId,
    required this.quantity,
  });

  bool get isValid => productId > 0 && warehouseId > 0 && quantity > 0;

  @override
  List<Object?> get props => [productId, warehouseId, quantity];
}

class ProductionStockReceiveCandidate extends Equatable {
  final int qualityCheckId;
  final int sampleId;
  final String productionOrderCode;
  final String status;
  final DateTime? createdAt;

  const ProductionStockReceiveCandidate({
    required this.qualityCheckId,
    required this.sampleId,
    required this.productionOrderCode,
    required this.status,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
    qualityCheckId,
    sampleId,
    productionOrderCode,
    status,
    createdAt,
  ];
}

class ProductionStockReceiveCandidatePage extends Equatable {
  final List<ProductionStockReceiveCandidate> items;
  final int totalCount;
  final int page;
  final bool hasNextPage;

  const ProductionStockReceiveCandidatePage({
    required this.items,
    required this.totalCount,
    required this.page,
    required this.hasNextPage,
  });

  @override
  List<Object?> get props => [items, totalCount, page, hasNextPage];
}

class ProductionStockReceiveDetail extends Equatable {
  final int qualityCheckId;
  final int sampleId;
  final int productionOrderId;
  final String productionOrderCode;
  final String productName;
  final double totalQuantity;
  final double acceptedQuantity;
  final double rejectedQuantity;
  final double quarantineQuantity;
  final int? warehouseId;
  final String? warehouseName;

  const ProductionStockReceiveDetail({
    required this.qualityCheckId,
    required this.sampleId,
    required this.productionOrderId,
    required this.productionOrderCode,
    required this.productName,
    required this.totalQuantity,
    required this.acceptedQuantity,
    required this.rejectedQuantity,
    required this.quarantineQuantity,
    this.warehouseId,
    this.warehouseName,
  });

  double get remainingQuantity {
    final remaining =
        totalQuantity -
        acceptedQuantity -
        rejectedQuantity -
        quarantineQuantity;
    return remaining > 0 ? remaining : 0;
  }

  @override
  List<Object?> get props => [
    qualityCheckId,
    sampleId,
    productionOrderId,
    productionOrderCode,
    productName,
    totalQuantity,
    acceptedQuantity,
    rejectedQuantity,
    quarantineQuantity,
    warehouseId,
    warehouseName,
  ];
}

class ProductionFinishedGoodsReceiveDraft extends Equatable {
  final int productionOrderId;
  final double acceptedQuantity;
  final int warehouseId;

  const ProductionFinishedGoodsReceiveDraft({
    required this.productionOrderId,
    required this.acceptedQuantity,
    required this.warehouseId,
  });

  bool get isValid =>
      productionOrderId > 0 && acceptedQuantity > 0 && warehouseId > 0;

  @override
  List<Object?> get props => [productionOrderId, acceptedQuantity, warehouseId];
}
