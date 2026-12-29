import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/inventory_workflow.dart';

class RawMaterialStockPageModel extends RawMaterialStockPage {
  const RawMaterialStockPageModel({
    required super.items,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory RawMaterialStockPageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    final values = _listFromPayload(payload);
    return RawMaterialStockPageModel(
      items: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            RawMaterialStockItem(
              id: readInt(value['id']) ?? 0,
              rawMaterialId: readInt(value['raw_material']) ?? 0,
              rawMaterialName:
                  readString(value['raw_material_name']) ?? 'Raw material',
              warehouseId: readInt(value['warehouse']) ?? 0,
              warehouseName: readString(value['warehouse_name']) ?? 'Warehouse',
              quantity: readDouble(value['quantity']) ?? 0,
              reservedQuantity: readDouble(value['reserved_quantity']) ?? 0,
              available: readDouble(value['available']),
              unitName:
                  readString(value['unit_name']) ??
                  readString(value['parameter_name']),
            ),
      ],
      totalCount: payload is Map<String, dynamic>
          ? readInt(payload['count']) ?? values.length
          : values.length,
      page: page,
      hasNextPage:
          payload is Map<String, dynamic> &&
          readString(payload['next']) != null,
    );
  }
}

class RawMaterialStockMovementModel extends RawMaterialStockMovement {
  const RawMaterialStockMovementModel({
    required super.id,
    required super.inventoryRawMaterialId,
    required super.rawMaterialName,
    required super.moveType,
    required super.quantity,
    super.unitName,
    super.referenceType,
    super.referenceId,
    super.userName,
    super.createdAt,
  });

  factory RawMaterialStockMovementModel.fromJson(Map<String, dynamic> json) {
    return RawMaterialStockMovementModel(
      id: readInt(json['id']) ?? 0,
      inventoryRawMaterialId: readInt(json['inventory_raw_material']) ?? 0,
      rawMaterialName: readString(json['raw_material_name']) ?? 'Raw material',
      moveType: InventoryMovementType.fromApi(readString(json['move_type'])),
      quantity: readDouble(json['quantity']) ?? 0,
      unitName: readString(json['base_unit']),
      referenceType: readString(json['reference_type']),
      referenceId: readString(json['reference_id']),
      userName: readUserLabel(json['user']),
      createdAt: readDate(json['created_at']),
    );
  }
}

class RawMaterialStockMovementPageModel extends RawMaterialStockMovementPage {
  const RawMaterialStockMovementPageModel({
    required super.items,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory RawMaterialStockMovementPageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    final values = _listFromPayload(payload);
    return RawMaterialStockMovementPageModel(
      items: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            RawMaterialStockMovementModel.fromJson(value),
      ],
      totalCount: _totalCount(payload, values),
      page: page,
      hasNextPage: _hasNextPage(payload),
    );
  }
}

class ProductStockItemModel extends ProductStockItem {
  const ProductStockItemModel({
    required super.id,
    required super.productId,
    required super.productName,
    required super.warehouseId,
    required super.warehouseName,
    required super.quantity,
    required super.reservedQuantity,
    super.available,
    required super.unitName,
  });

  factory ProductStockItemModel.fromJson(Map<String, dynamic> json) {
    return ProductStockItemModel(
      id: readInt(json['id']) ?? 0,
      productId: readInt(json['product']) ?? 0,
      productName: readString(json['product_name']) ?? 'Product',
      warehouseId: readInt(json['warehouse']) ?? 0,
      warehouseName: readString(json['warehouse_name']) ?? 'Warehouse',
      quantity: readDouble(json['quantity']) ?? 0,
      reservedQuantity: readDouble(json['reserved_quantity']) ?? 0,
      available: readDouble(json['available']),
      unitName: 'kg',
    );
  }
}

class ProductStockPageModel extends ProductStockPage {
  const ProductStockPageModel({
    required super.items,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory ProductStockPageModel.fromJson(Object? payload, {required int page}) {
    final values = _listFromPayload(payload);
    return ProductStockPageModel(
      items: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            ProductStockItemModel.fromJson(value),
      ],
      totalCount: payload is Map<String, dynamic>
          ? readInt(payload['count']) ?? values.length
          : values.length,
      page: page,
      hasNextPage:
          payload is Map<String, dynamic> &&
          readString(payload['next']) != null,
    );
  }
}

class ProductStockMovementModel extends ProductStockMovement {
  const ProductStockMovementModel({
    required super.id,
    required super.inventoryProductId,
    required super.productName,
    super.warehouseName,
    required super.moveType,
    required super.quantity,
    super.unitName,
    super.referenceType,
    super.referenceId,
    super.userName,
    super.createdAt,
  });

  factory ProductStockMovementModel.fromJson(Map<String, dynamic> json) {
    final inventory = json['inventory_product'];
    final inventoryMap = inventory is Map<String, dynamic>
        ? inventory
        : const <String, dynamic>{};
    return ProductStockMovementModel(
      id: readInt(json['id']) ?? 0,
      inventoryProductId:
          readInt(json['inventory_product_id']) ??
          readInt(inventoryMap['id']) ??
          readInt(inventory) ??
          0,
      productName:
          readString(json['product_name']) ??
          readString(inventoryMap['product_name']) ??
          'Product',
      warehouseName:
          readString(json['warehouse_name']) ??
          readString(inventoryMap['warehouse_name']),
      moveType: InventoryMovementType.fromApi(readString(json['move_type'])),
      quantity: readDouble(json['quantity']) ?? 0,
      unitName:
          readString(json['unit_name']) ??
          readString(inventoryMap['unit_name']),
      referenceType: readString(json['reference_type']),
      referenceId: readString(json['reference_id']),
      userName: readString(json['user_name']) ?? readUserLabel(json['user']),
      createdAt: readDate(json['created_at']),
    );
  }
}

class ProductStockMovementPageModel extends ProductStockMovementPage {
  const ProductStockMovementPageModel({
    required super.items,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory ProductStockMovementPageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    final values = _listFromPayload(payload);
    return ProductStockMovementPageModel(
      items: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            ProductStockMovementModel.fromJson(value),
      ],
      totalCount: _totalCount(payload, values),
      page: page,
      hasNextPage: _hasNextPage(payload),
    );
  }
}

class ProductionStockReceiveCandidateModel
    extends ProductionStockReceiveCandidate {
  const ProductionStockReceiveCandidateModel({
    required super.qualityCheckId,
    required super.sampleId,
    required super.productionOrderCode,
    required super.status,
    super.createdAt,
  });

  factory ProductionStockReceiveCandidateModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ProductionStockReceiveCandidateModel(
      qualityCheckId: readInt(json['id']) ?? 0,
      sampleId: readInt(json['received_product']) ?? 0,
      productionOrderCode:
          readString(json['production_order_code']) ?? 'Production order',
      status: readString(json['status']) ?? 'accepted',
      createdAt: readDate(json['created_at']),
    );
  }
}

class ProductionStockReceiveCandidatePageModel
    extends ProductionStockReceiveCandidatePage {
  const ProductionStockReceiveCandidatePageModel({
    required super.items,
    required super.totalCount,
    required super.page,
    required super.hasNextPage,
  });

  factory ProductionStockReceiveCandidatePageModel.fromJson(
    Object? payload, {
    required int page,
  }) {
    final values = _listFromPayload(payload);
    return ProductionStockReceiveCandidatePageModel(
      items: [
        for (final value in values)
          if (value is Map<String, dynamic>)
            ProductionStockReceiveCandidateModel.fromJson(value),
      ],
      totalCount: _totalCount(payload, values),
      page: page,
      hasNextPage: _hasNextPage(payload),
    );
  }
}

class ProductionStockReceiveDetailModel extends ProductionStockReceiveDetail {
  const ProductionStockReceiveDetailModel({
    required super.qualityCheckId,
    required super.sampleId,
    required super.productionOrderId,
    required super.productionOrderCode,
    required super.productName,
    required super.totalQuantity,
    required super.acceptedQuantity,
    required super.rejectedQuantity,
    required super.quarantineQuantity,
    super.warehouseId,
    super.warehouseName,
  });

  factory ProductionStockReceiveDetailModel.fromPayload({
    required ProductionStockReceiveCandidate candidate,
    required Map<String, dynamic> sampleJson,
    required Map<String, dynamic> orderJson,
  }) {
    final orderId =
        readInt(sampleJson['production_order']) ??
        readInt(orderJson['id']) ??
        0;
    final orderCode =
        readString(orderJson['order_no']) ??
        readString(sampleJson['production_order_no']) ??
        candidate.productionOrderCode;
    return ProductionStockReceiveDetailModel(
      qualityCheckId: candidate.qualityCheckId,
      sampleId: candidate.sampleId,
      productionOrderId: orderId,
      productionOrderCode: orderCode,
      productName:
          readString(orderJson['product_display_name']) ??
          readString(orderJson['product_name_name']) ??
          readString(orderJson['product_name']) ??
          'Product',
      totalQuantity: readDouble(orderJson['total_tons']) ?? 0,
      acceptedQuantity: readDouble(orderJson['accepted_quantity']) ?? 0,
      rejectedQuantity: readDouble(orderJson['rejected_quantity']) ?? 0,
      quarantineQuantity: readDouble(orderJson['quarantine_quantity']) ?? 0,
      warehouseId: readInt(orderJson['warehouse_finished_goods']),
      warehouseName: readString(orderJson['warehouse_finished_goods_name']),
    );
  }
}

List<dynamic> _listFromPayload(Object? payload) {
  if (payload is List<dynamic>) {
    return payload;
  }
  if (payload is Map<String, dynamic>) {
    final values = payload['results'];
    if (values is List<dynamic>) {
      return values;
    }
  }
  return const [];
}

int _totalCount(Object? payload, List<dynamic> values) {
  return payload is Map<String, dynamic>
      ? readInt(payload['count']) ?? values.length
      : values.length;
}

bool _hasNextPage(Object? payload) {
  return payload is Map<String, dynamic> && readString(payload['next']) != null;
}
