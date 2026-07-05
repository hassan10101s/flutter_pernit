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
              id: _readInt(value['id']) ?? 0,
              rawMaterialId: _readInt(value['raw_material']) ?? 0,
              rawMaterialName:
                  _readString(value['raw_material_name']) ?? 'Raw material',
              warehouseId: _readInt(value['warehouse']) ?? 0,
              warehouseName:
                  _readString(value['warehouse_name']) ?? 'Warehouse',
              quantity: _readDouble(value['quantity']) ?? 0,
              reservedQuantity: _readDouble(value['reserved_quantity']) ?? 0,
              available: _readDouble(value['available']),
              unitName: _readString(value['parameter_name']),
            ),
      ],
      totalCount: payload is Map<String, dynamic>
          ? _readInt(payload['count']) ?? values.length
          : values.length,
      page: page,
      hasNextPage:
          payload is Map<String, dynamic> &&
          _readString(payload['next']) != null,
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
      id: _readInt(json['id']) ?? 0,
      inventoryRawMaterialId: _readInt(json['inventory_raw_material']) ?? 0,
      rawMaterialName: _readString(json['raw_material_name']) ?? 'Raw material',
      moveType: InventoryMovementType.fromApi(_readString(json['move_type'])),
      quantity: _readDouble(json['quantity']) ?? 0,
      unitName: _readString(json['base_unit']),
      referenceType: _readString(json['reference_type']),
      referenceId: _readString(json['reference_id']),
      userName: _readUserLabel(json['user']),
      createdAt: _readDate(json['created_at']),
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
      id: _readInt(json['id']) ?? 0,
      productId: _readInt(json['product']) ?? 0,
      productName: _readString(json['product_name']) ?? 'Product',
      warehouseId: _readInt(json['warehouse']) ?? 0,
      warehouseName: _readString(json['warehouse_name']) ?? 'Warehouse',
      quantity: _readDouble(json['quantity']) ?? 0,
      reservedQuantity: _readDouble(json['reserved_quantity']) ?? 0,
      available: _readDouble(json['available']),
      unitName: _readString(json['unit_name']),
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
          ? _readInt(payload['count']) ?? values.length
          : values.length,
      page: page,
      hasNextPage:
          payload is Map<String, dynamic> &&
          _readString(payload['next']) != null,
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
      id: _readInt(json['id']) ?? 0,
      inventoryProductId:
          _readInt(json['inventory_product_id']) ??
          _readInt(inventoryMap['id']) ??
          0,
      productName:
          _readString(json['product_name']) ??
          _readString(inventoryMap['product_name']) ??
          'Product',
      warehouseName: _readString(inventoryMap['warehouse_name']),
      moveType: InventoryMovementType.fromApi(_readString(json['move_type'])),
      quantity: _readDouble(json['quantity']) ?? 0,
      unitName: _readString(inventoryMap['unit_name']),
      referenceType: _readString(json['reference_type']),
      referenceId: _readString(json['reference_id']),
      userName: _readUserLabel(json['user']),
      createdAt: _readDate(json['created_at']),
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
      qualityCheckId: _readInt(json['id']) ?? 0,
      sampleId: _readInt(json['received_product']) ?? 0,
      productionOrderCode:
          _readString(json['production_order_code']) ?? 'Production order',
      status: _readString(json['status']) ?? 'accepted',
      createdAt: _readDate(json['created_at']),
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
        _readInt(sampleJson['production_order']) ??
        _readInt(orderJson['id']) ??
        0;
    final orderCode =
        _readString(orderJson['order_no']) ??
        _readString(sampleJson['production_order_no']) ??
        candidate.productionOrderCode;
    return ProductionStockReceiveDetailModel(
      qualityCheckId: candidate.qualityCheckId,
      sampleId: candidate.sampleId,
      productionOrderId: orderId,
      productionOrderCode: orderCode,
      productName:
          _readString(orderJson['product_display_name']) ??
          _readString(orderJson['product_name_name']) ??
          _readString(orderJson['product_name']) ??
          'Product',
      totalQuantity: _readDouble(orderJson['total_tons']) ?? 0,
      acceptedQuantity: _readDouble(orderJson['accepted_quantity']) ?? 0,
      rejectedQuantity: _readDouble(orderJson['rejected_quantity']) ?? 0,
      quarantineQuantity: _readDouble(orderJson['quarantine_quantity']) ?? 0,
      warehouseId: _readInt(orderJson['warehouse_finished_goods']),
      warehouseName: _readString(orderJson['warehouse_finished_goods_name']),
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
      ? _readInt(payload['count']) ?? values.length
      : values.length;
}

bool _hasNextPage(Object? payload) {
  return payload is Map<String, dynamic> &&
      _readString(payload['next']) != null;
}

int? _readInt(Object? value) {
  if (value is int) {
    return value;
  }
  return int.tryParse(value?.toString() ?? '');
}

double? _readDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '');
}

String? _readString(Object? value) {
  final normalized = value?.toString().trim();
  if (normalized == null || normalized.isEmpty || normalized == 'null') {
    return null;
  }
  return normalized;
}

DateTime? _readDate(Object? value) {
  final text = _readString(value);
  return text == null ? null : DateTime.tryParse(text);
}

String? _readUserLabel(Object? value) {
  if (value is Map<String, dynamic>) {
    return _readString(value['username']) ??
        _readString(value['name']) ??
        _readString(value['id']);
  }
  return _readString(value);
}
