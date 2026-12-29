import '../../domain/production_domain.dart';
import '../../domain/production_workflow_domain.dart';
import 'production_mappers.dart' show productionOrderDisplayNo;

// --- Public mapper entry points ---

ProductionWorkflowOrder parseOrder(Map<String, dynamic> json) {
  final phases = _maps(json['phases']).map(parsePhase).toList(growable: false);
  return ProductionWorkflowOrder(
    id: parseInt(json['id']) ?? 0,
    orderNo: _text(json['order_no']),
    displayOrderNo: productionOrderDisplayNo(json),
    productId: parseInt(json['product']) ?? 0,
    productName: _text(json['product_name_display']),
    formulaId: parseInt(json['formula']) ?? 0,
    formulaName: _text(json['formula_name']),
    productionLineId: parseInt(json['production_line']) ?? 0,
    productionLineName: _display(json['production_line_detail']),
    warehouseId: parseInt(json['warehouse_finished_goods']) ?? 0,
    warehouseName: _display(json['warehouse_finished_goods_detail']),
    plannedQuantityKg: _text(json['planned_quantity_kg']),
    plannedMaterialConsumptionKg: _nullableText(
      json['planned_material_consumption_kg'],
    ),
    acceptedTons: _text(json['accepted_quantity'] ?? 0),
    rejectedTons: _text(json['rejected_quantity'] ?? 0),
    heldTons: _text(json['quarantine_quantity'] ?? 0),
    packingFilledKg: _kg(json['packing_filled_kg'] ?? 0),
    packingRemainingKg: _kg(json['packing_remaining_kg'] ?? 0),
    outputMode: _nullableText(json['output_mode']) ?? 'packed',
    status: _text(json['status']),
    runtimeStatus: _text(json['runtime_status']),
    totalDeliveredKg: _text(json['total_delivered_kg']),
    totalConsumedKg: _text(json['total_consumed_kg']),
    actualRunningSeconds: parseInt(json['actual_running_seconds']) ?? 0,
    phases: phases,
    silos: _maps(json['line_silo_balances'])
        .map(
          (item) => ProductionSiloBalance(
            isShared: item['is_shared'] == true,
            rawMaterialName: _nullableText(item['current_raw_material_name']),
            isExpired: item['is_expired'] == true,
            id: parseInt(item['id']) ?? 0,
            code: _text(item['code']),
            name: _text(item['name']),
            rawMaterialId: parseInt(item['current_raw_material']),
            inputUnit: _nullableText(item['input_unit']) ?? 'ton',
            physicalKg: _text(
              item['physical_quantity_kg'] ?? item['available_quantity_kg'],
            ),
            availableQuantityKg: _text(item['available_quantity_kg']),
          ),
        )
        .toList(growable: false),
    deliveries: _maps(
      json['material_deliveries'],
    ).map(parseDelivery).toList(growable: false),
    consumptions: _maps(
      json['material_consumptions'],
    ).map(parseConsumption).toList(growable: false),
    batches: _maps(
      json['finished_goods_batches'],
    ).map(parseBatchSummary).toList(growable: false),
    downtimes: _maps(
      json['downtimes'] ?? json['downtime_records'],
    ).map(parseDowntime).toList(growable: false),
  );
}

ProductionPhase parsePhase(Map<String, dynamic> json) => ProductionPhase(
  id: parseInt(json['id']) ?? 0,
  sequence: parseInt(json['sequence']) ?? 0,
  formulaId: parseInt(json['formula']) ?? 0,
  formulaCode: _text(json['formula_code']),
  formulaVersion: parseInt(json['formula_version']) ?? 0,
  plannedInputKg: _text(json['planned_material_input_kg']),
  startedAt: _date(json['started_at']),
  endedAt: _date(json['ended_at']),
  requirements: _maps(json['material_requirements'])
      .map(
        (item) => ProductionRequirement(
          id: parseInt(item['id']) ?? 0,
          rawMaterialId: parseInt(item['raw_material']) ?? 0,
          rawMaterialName: _text(item['raw_material_name']),
          requiredQuantityKg: _text(item['required_quantity_kg']),
        ),
      )
      .toList(growable: false),
);

ProductionDelivery parseDelivery(Map<String, dynamic> json) =>
    ProductionDelivery(
      id: parseInt(json['id']) ?? 0,
      requirementId: parseInt(json['material_requirement']) ?? 0,
      siloId: parseInt(json['silo']) ?? 0,
      sourceLabel: _sourceLabel(json['source_detail']),
      deliveredQuantityKg: _text(json['delivered_quantity_kg']),
      sourceBagCount: parseInt(json['source_bag_count']),
      nominalQuantityKg: _nullableText(json['nominal_source_quantity_kg']),
      varianceWarning: json['variance_warning'] == true,
      recordedAt: _date(json['recorded_at']),
    );

ProductionConsumption parseConsumption(Map<String, dynamic> json) {
  final detail = json['requirement_detail'];
  String rawName = '';
  if (detail is Map && detail['raw_material'] is Map) {
    rawName = _text((detail['raw_material'] as Map)['name']);
  }
  return ProductionConsumption(
    id: parseInt(json['id']) ?? 0,
    requirementId: parseInt(json['material_requirement']) ?? 0,
    siloId: parseInt(json['silo']) ?? 0,
    rawMaterialName: rawName,
    consumedQuantityKg: _text(json['consumed_quantity_kg']),
    reversesConsumptionId: parseInt(json['reverses_consumption']),
    varianceWarning: json['variance_warning'] == true,
    recordedAt: _date(json['recorded_at']),
  );
}

ProductionBatchSummary parseBatchSummary(Map<String, dynamic> json) =>
    ProductionBatchSummary(
      id: parseInt(json['id']) ?? 0,
      ownerOrder: parseInt(json["production_order"]),
      shareKg: _nullableText(json["order_share_kg"]),
      batchCode: _text(json['batch_code']),
      weightKg: _text(json['received_weight_kg'] ?? 0),
      bagCount: parseInt(json['total_bags']) ?? 0,
      qcStatus: _text(json['qc_status']),
    );

DowntimeRecord parseDowntime(Map<String, dynamic> json) => DowntimeRecord(
  id: parseInt(json['id']) ?? 0,
  operatorName: _text(json['stopped_by_name']),
  category: _text(json['category']),
  reason: _text(json['reason']),
  startedAt: _date(json['stopped_at'] ?? json['started_at']) ?? DateTime(0),
  endedAt: _date(json['resumed_at'] ?? json['ended_at']),
  durationSeconds: parseInt(json['duration_seconds']),
);

EligibleMaterialSource parseEligibleSource(Map<String, dynamic> json) {
  final detail = json['source_detail'] is Map
      ? Map<String, dynamic>.from(json['source_detail'] as Map)
      : const <String, dynamic>{};
  // المورّد والتاريخ والمخزن حقول وصفية: تُقرأ من أعلى مستوى أو من
  // كائنات التفاصيل المتداخلة إن أرسلها الخادم، وتظل غائبة بخلاف ذلك.
  final supplierName =
      _nullableText(json['supplier_name']) ??
      _nullableText(detail['supplier_name']) ??
      _display(json['supplier_detail']).nullIfEmpty ??
      _display(detail['supplier']);
  final receivedAt =
      _date(json['received_at'] ?? json['vehicle_arrived_at']) ??
      _date(json['created_at'] ?? json['receipt_date'] ?? json['date']) ??
      _date(detail['received_at'] ?? detail['vehicle_arrived_at']) ??
      _date(detail['created_at'] ?? detail['receipt_date'] ?? detail['date']);
  final warehouseName =
      _nullableText(json['warehouse_name']) ??
      _nullableText(detail['warehouse_name']) ??
      _display(json['warehouse_detail']).nullIfEmpty ??
      _display(detail['warehouse']);
  return EligibleMaterialSource(
    id: parseInt(json['id']) ?? 0,
    sourceType: _text(json['source_type']),
    label: _display(json['source_detail']),
    rawMaterialName: _text(json['raw_material_name']),
    receiptBatchCode: _text(json['receipt_batch_code']),
    supplierLotNo: _text(json['supplier_lot_no']),
    availableQuantityKg: _text(json['available_quantity_kg']),
    availableBags: parseInt(json['available_bags']),
    sourceWarehouseId: parseInt(json['source_warehouse']),
    isExpired: json['is_expired'] == true,
    expiryDate: _nullableText(json['expiry_date']),
    sourceStorageSiloId: parseInt(json['source_storage_silo']),
    handlingMode: _text(json['handling_mode']),
    supplierName: supplierName.nullIfEmpty,
    receivedAt: receivedAt,
    warehouseName: warehouseName.nullIfEmpty,
  );
}

extension on String? {
  String? get nullIfEmpty => (this == null || this!.isEmpty) ? null : this;
}

ProductionLookup parseLookup(
  Map<String, dynamic> json,
  ProductionWorkflowLookupType type,
) {
  final label = switch (type) {
    ProductionWorkflowLookupType.productionLines => _first(json, [
      'line_name',
      'name',
    ]),
    ProductionWorkflowLookupType.salesOrders => _first(json, [
      'order_no',
      'customer_name',
    ]),
    ProductionWorkflowLookupType.packageSpecs => _first(json, [
      'name',
      'package_weight_kg',
    ]),
    _ => _first(json, ['name', 'display_name', 'short_code']),
  };
  return ProductionLookup(
    id: parseInt(json['id']) ?? 0,
    label: label,
    subtitle: _nullableText(
      json['package_weight_kg'] ?? json['short_code'] ?? json['code'],
    ),
    // The product-package-specs list endpoint exposes no `product` /
    // `is_active` filters, so the repository filters package specs
    // client-side using this metadata (see searchLookups).
    metadata: type == ProductionWorkflowLookupType.packageSpecs
        ? {
            if (parseInt(json['product']) case final product?)
              'product': product.toString(),
            if (json['is_active'] is bool)
              'is_active': (json['is_active'] as bool).toString(),
          }
        : const {},
  );
}

List<Map<String, dynamic>> parseItems(Object? value) {
  final source = value is Map ? value['results'] : value;
  return _maps(source);
}

int? parseInt(Object? value) => switch (value) {
  int value => value,
  String value => int.tryParse(value),
  _ => null,
};

// --- Private helpers ---

List<Map<String, dynamic>> _maps(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

String _display(Object? value) {
  if (value is! Map) return '';
  return _first(Map<String, dynamic>.from(value), [
    'display_name',
    'name',
    'label',
    'code',
  ]);
}

String _sourceLabel(Object? value) {
  if (value is! Map) return '';
  return _first(Map<String, dynamic>.from(value), [
    'receipt_batch_code',
    'name',
    'type',
  ]);
}

String _first(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = _text(json[key]);
    if (value.isNotEmpty) return value;
  }
  return '';
}

String _text(Object? value) => value?.toString().trim() ?? '';
String? _nullableText(Object? value) {
  final text = _text(value);
  return text.isEmpty ? null : text;
}

DateTime? _date(Object? value) => DateTime.tryParse(_text(value));
double _kg(dynamic v) => double.parse(v.toString());
PackingBoard parsePacking(Map<String, dynamic> json) => (
  create: json['can_create'] == true,
  fill: json['can_fill'] == true,
  draw: json['can_draw'] == true,
  warehouses: [
    for (final w in _maps(json['warehouses']))
      (id: w['id'] as int, name: _text(w['name'])),
  ],
  orders: [
    for (final o in _maps(json['orders']))
      (
        id: o['id'] as int,
        label: _text(o['label']),
        line: _text(o['line']),
        product: _text(o['product']),
        productId: o['product_id'] as int,
        warehouse: o['warehouse'] as int,
        kg: _kg(o['kg']),
      ),
  ],
  specs: [
    for (final p in _maps(json['packages']))
      (
        id: p['id'] as int,
        productId: p['product_id'] as int,
        name: _text(p['name']),
        kg: _text(p['package_weight_kg']),
      ),
  ],
  silos: [
    for (final s in _maps(json['silos']))
      PackingBin(
        id: s['id'],
        warehouse: s['warehouse'],
        revision: s['revision'],
        productId: s['product_id'],
        name: _text(s['name']),
        code: _text(s['code']),
        warehouseName: _text(s['warehouse_name']),
        product: _text(s['product']),
        capacity: _kg(s['capacity_kg']),
        layers: [
          for (final row in _maps(s['layers']))
            (
              id: row['id'] as int,
              orderId: row['order_id'] as int,
              order: _text(row['order']),
              kg: _kg(row['kg']),
            ),
        ],
      ),
  ],
);
List<PackingEvent> parsePackingEvents(Map<String, dynamic> json) => [
  for (final e in _maps(json['events']))
    (
      order: _text(e['order']),
      orderId: e['order_id'] as int,
      at: _text(e['at']),
      actor: _text(e['operator']),
      kind: _text(e['kind']),
      reference: _text(e['reference']),
      kg: _kg(e['kg']),
    ),
];
