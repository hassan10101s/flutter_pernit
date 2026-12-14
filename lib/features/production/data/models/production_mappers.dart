import '../../../../core/helpers/json_helpers.dart';
import '../../domain/production_domain.dart';

export '../../../../core/helpers/json_helpers.dart';
export '../../../../core/network/network_guard.dart';
export '../../../../core/pagination/page_payload.dart';

ProductionLookup lookupFromJson(
  Map<String, dynamic> json, {
  required List<String> labelKeys,
  required List<String> subtitleKeys,
}) {
  final id = readInt(json, const ['id']) ?? 0;
  final label = readFirstString(json, labelKeys) ?? id.toString();
  final subtitle = subtitleKeys
      .map((key) => readString(json, key))
      .whereType<String>()
      .where((value) => value.trim().isNotEmpty && value.trim() != label)
      .join(' | ');

  return ProductionLookup(
    id: id,
    label: label,
    subtitle: subtitle.isEmpty ? null : subtitle,
    metadata: {
      for (final entry in json.entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    },
  );
}

ProductionOrder productionOrderFromJson(Map<String, dynamic> json) {
  return ProductionOrder(
    id: readInt(json, const ['id']) ?? 0,
    orderNo: readString(json, 'order_no') ?? '',
    displayOrderNo: productionOrderDisplayNo(json),
    productId: readInt(json, const ['product', 'product_name']) ?? 0,
    productName:
        readString(json, 'product_name_display') ??
        readString(json, 'product_name_name') ??
        readString(json, 'product_name_label'),
    formulaId: readInt(json, const ['formula']) ?? 0,
    formulaName: readString(json, 'formula_name'),
    totalTons: readString(json, 'total_tons') ?? '0',
    status: readString(json, 'status') ?? 'planned',
    scheduledStart: readDate(json, 'scheduled_start'),
    actualStart: readDate(json, 'actual_start'),
    actualEnd: readDate(json, 'actual_end'),
    warehouseFinishedGoodsId: readInt(json, const ['warehouse_finished_goods']),
    warehouseFinishedGoodsName: readString(
      json,
      'warehouse_finished_goods_name',
    ),
    createdAt: readDate(json, 'created_at'),
    updatedAt: readDate(json, 'updated_at'),
  );
}

ProductionMaterial productionMaterialFromJson(Map<String, dynamic> json) {
  return ProductionMaterial(
    id: readInt(json, const ['id']) ?? 0,
    productionOrderId: readInt(json, const ['production_order']) ?? 0,
    receivedRawMaterialId:
        readInt(json, const ['raw_material', 'raw_material_received']) ?? 0,
    rawMaterialName:
        readString(json, 'raw_material_name') ??
        readString(json, 'raw_material_detail') ??
        '',
    quantityTons: json['required_quantity_kg'] == null
        ? readString(json, 'quantity_tons')
        : (double.parse(json['required_quantity_kg'].toString()) / 1000)
              .toString(),
    createdAt: readDate(json, 'created_at'),
    updatedAt: readDate(json, 'updated_at'),
  );
}

List<Map<String, dynamic>> maps(Object? value) {
  return value is List
      ? value.whereType<Map<String, dynamic>>().toList(growable: false)
      : const [];
}

String? formatDateTime(DateTime? date) {
  if (date == null) {
    return null;
  }
  return date.toIso8601String();
}

Map<String, dynamic> orderPayload(ProductionOrderDraft draft) {
  return {
    'product_name': draft.productId,
    'formula': draft.formulaId,
    'total_tons': draft.totalTons.trim(),
    'status': draft.status.trim(),
    'scheduled_start': formatDateTime(draft.scheduledStart),
    'warehouse_finished_goods': draft.warehouseFinishedGoodsId,
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> orderPayloadFromEntity(ProductionOrder order) {
  return {
    'product_name': order.productId,
    'formula': order.formulaId,
    'total_tons': order.totalTons,
    'status': order.status,
    'scheduled_start': formatDateTime(order.scheduledStart),
    'warehouse_finished_goods': order.warehouseFinishedGoodsId,
  }..removeWhere((_, value) => value == null || value == '');
}

Map<String, dynamic> materialPayload(ProductionMaterialDraft draft) {
  return {
    'production_order': draft.productionOrderId,
    'raw_material_received': draft.receivedRawMaterialId,
    'quantity_tons': draft.quantityTons?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}

String productionOrderDisplayNo(Map<String, dynamic> json) {
  final original = readString(json, 'order_no') ?? '';
  final isUuid = RegExp(
    r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  ).hasMatch(original);
  if (original.isNotEmpty && !isUuid) return original;
  final id = readInt(json, const ['id']);
  if (id == null || id <= 0) return original;
  final sequence = id.toString().padLeft(4, '0');
  final timestamp = readString(json, 'created_at') ?? '';
  final date = RegExp(r'^\d{4}-\d{2}-\d{2}').stringMatch(timestamp);
  return date == null
      ? 'PO-$sequence'
      : '${date.replaceAll('-', '')}-$sequence';
}
