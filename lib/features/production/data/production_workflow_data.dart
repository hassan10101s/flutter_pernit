import 'package:dio/dio.dart';

import '../../../core/config/env_config.dart';
import '../../../core/data/models/workflow_info_model.dart';
import '../../../core/domain/entities/workflow_info.dart';
import '../../../core/errors/api_error_handler.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/network/connection_checker.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../../../core/pagination/paginated_page.dart';
import '../domain/production_domain.dart';
import '../domain/production_workflow_domain.dart';

abstract class ProductionWorkflowRemoteDataSource {
  Future<Map<String, dynamic>> getOrder(int id);
  Future<Map<String, dynamic>> getWorkflow(int id);
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data);
  Future<List<Map<String, dynamic>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
  });
  Future<Map<String, dynamic>> getEligibleSources(
    int orderId,
    int requirementId,
    int page,
  );
  Future<void> reserve(int orderId, Map<String, dynamic> data);
  Future<void> deliver(int orderId, FormData data);
  Future<void> consume(int orderId, Map<String, dynamic> data);
  Future<void> reverseConsumption(
    int orderId,
    int consumptionId,
    Map<String, dynamic> data,
  );
  Future<void> executeAction(
    int orderId,
    String action,
    Map<String, dynamic> data,
  );
}

class DioProductionWorkflowRemoteDataSource
    implements ProductionWorkflowRemoteDataSource {
  final Dio _dio;
  CancelToken? _detailToken;
  CancelToken? _workflowToken;
  CancelToken? _sourceToken;
  final Map<ProductionWorkflowLookupType, CancelToken> _lookupTokens = {};

  DioProductionWorkflowRemoteDataSource(this._dio);

  @override
  Future<Map<String, dynamic>> getOrder(int id) async {
    _detailToken?.cancel();
    _detailToken = CancelToken();
    final response = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$id/',
      cancelToken: _detailToken,
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> getWorkflow(int id) async {
    _workflowToken?.cancel();
    _workflowToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrderWorkflow(id),
      cancelToken: _workflowToken,
    );
    return _map(response.data);
  }

  @override
  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> data) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productionOrders,
      data: data,
      options: _idempotent(),
    );
    return _map(response.data);
  }

  @override
  Future<List<Map<String, dynamic>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
  }) async {
    _lookupTokens[type]?.cancel();
    final token = CancelToken();
    _lookupTokens[type] = token;
    final endpoint = switch (type) {
      ProductionWorkflowLookupType.products => ApiConstants.products,
      ProductionWorkflowLookupType.formulas => ApiConstants.formulas,
      ProductionWorkflowLookupType.productionLines =>
        ApiConstants.productionLines,
      ProductionWorkflowLookupType.warehouses => ApiConstants.warehouses,
      ProductionWorkflowLookupType.salesOrders => ApiConstants.salesOrders,
      ProductionWorkflowLookupType.packageSpecs =>
        ApiConstants.productPackageSpecs,
    };
    final response = await _dio.get<dynamic>(
      endpoint,
      queryParameters: {
        'page': 1,
        if (search?.trim().isNotEmpty ?? false) 'search': search!.trim(),
        if (type == ProductionWorkflowLookupType.formulas) 'status': 'approved',
        if (productId != null &&
            (type == ProductionWorkflowLookupType.formulas ||
                type == ProductionWorkflowLookupType.packageSpecs))
          'product': productId,
        if (type == ProductionWorkflowLookupType.warehouses)
          'warehouse_type': 'finished_goods',
      },
      cancelToken: token,
    );
    return _items(response.data);
  }

  @override
  Future<Map<String, dynamic>> getEligibleSources(
    int orderId,
    int requirementId,
    int page,
  ) async {
    _sourceToken?.cancel();
    _sourceToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productionOrderEligibleMaterialSources(orderId),
      queryParameters: {'material_requirement': requirementId, 'page': page},
      cancelToken: _sourceToken,
    );
    return response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : {
            'count': (response.data as List?)?.length ?? 0,
            'results': response.data,
          };
  }

  @override
  Future<void> reserve(int orderId, Map<String, dynamic> data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderReserveMaterials(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> deliver(int orderId, FormData data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderMaterialDeliveries(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> consume(int orderId, Map<String, dynamic> data) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderMaterialConsumptions(orderId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> reverseConsumption(
    int orderId,
    int consumptionId,
    Map<String, dynamic> data,
  ) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderReverseConsumption(orderId, consumptionId),
      data: data,
      options: _idempotent(),
    );
  }

  @override
  Future<void> executeAction(
    int orderId,
    String action,
    Map<String, dynamic> data,
  ) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderAction(orderId, action),
      data: data,
      options: _idempotent(),
    );
  }

  Options _idempotent() =>
      Options(extra: const {IdempotencyInterceptor.requiredExtraKey: true});
}

class ProductionWorkflowRepositoryImpl implements ProductionWorkflowRepository {
  final ProductionWorkflowRemoteDataSource _remote;
  final ConnectionChecker _connection;
  final ApiErrorHandler _errors;
  final EnvConfig _env;

  const ProductionWorkflowRepositoryImpl(
    this._remote,
    this._connection,
    this._errors,
    this._env,
  );

  @override
  Future<ApiResult<ProductionWorkflowOrder>> loadOrder(int id) =>
      _validated(id > 0, () async => _order(await _remote.getOrder(id)));

  @override
  Future<ApiResult<WorkflowInfo>> loadWorkflow(int id) => _validated(
    id > 0,
    () async =>
        WorkflowInfoModel.fromJson(await _remote.getWorkflow(id)).toEntity(),
  );

  @override
  Future<ApiResult<ProductionWorkflowOrder>> createOrder(
    ProductionCreateDraft draft,
  ) => _validated(
    draft.isValid,
    () async => _order(
      await _remote.createOrder({
        'product': draft.productId,
        'formula': draft.formulaId,
        'planned_quantity': draft.plannedQuantity.trim(),
        'planned_unit': draft.plannedUnit,
        'production_line': draft.productionLineId,
        'warehouse': draft.warehouseId,
        if (draft.scheduledStart != null)
          'scheduled_start': draft.scheduledStart!.toIso8601String(),
        if (draft.sourceSalesOrderId != null)
          'source_sales_order': draft.sourceSalesOrderId,
        if (draft.notes?.trim().isNotEmpty ?? false)
          'notes': draft.notes!.trim(),
      }),
    ),
  );

  @override
  Future<ApiResult<List<ProductionLookup>>> searchLookups(
    ProductionWorkflowLookupType type, {
    String? search,
    int? productId,
  }) => _execute(() async {
    final values = await _remote.searchLookups(
      type,
      search: search,
      productId: productId,
    );
    return values
        .map((json) => _lookup(json, type))
        .where((item) => item.id > 0 && item.label.isNotEmpty)
        .toList(growable: false);
  });

  @override
  Future<ApiResult<PaginatedPage<EligibleMaterialSource>>> loadEligibleSources(
    int orderId,
    int requirementId, {
    int page = 1,
  }) => _validated(orderId > 0 && requirementId > 0, () async {
    final payload = await _remote.getEligibleSources(
      orderId,
      requirementId,
      page,
    );
    final values = _items(payload);
    return PaginatedPage(
      items: values.map(_eligible).toList(growable: false),
      page: page,
      totalCount: _int(payload['count']) ?? values.length,
      hasMore: payload['next'] != null,
    );
  });

  @override
  Future<ApiResult<bool>> reserve(
    int orderId,
    List<MaterialReservationDraft> items,
  ) => _validated(
    orderId > 0 && items.isNotEmpty && items.every((item) => item.isValid),
    () async {
      await _remote.reserve(orderId, {
        'items': items
            .map(
              (item) => {
                'material_requirement': item.requirementId,
                if (item.source.sourceType == 'received_raw_material')
                  'received_raw_material': item.source.id,
                if (item.source.sourceType == 'rework_lot')
                  'rework_lot': item.source.id,
                'quantity': item.quantity.trim(),
                'unit': item.unit,
              },
            )
            .toList(growable: false),
      });
      return true;
    },
  );

  @override
  Future<ApiResult<bool>> deliver(int orderId, MaterialDeliveryDraft draft) =>
      _validated(orderId > 0 && draft.isValid, () async {
        final values = <String, dynamic>{
          'material_requirement': draft.requirementId,
          'silo': draft.siloId,
          'unit': draft.unit,
          if (draft.notes?.trim().isNotEmpty ?? false)
            'notes': draft.notes!.trim(),
        };
        if (draft.source.sourceType == 'received_raw_material') {
          values['received_raw_material'] = draft.source.id;
          values['quantity'] = draft.quantity.trim();
        } else if (draft.source.sourceType == 'bulk_warehouse') {
          values['source_warehouse'] = draft.source.id;
          values['quantity'] = draft.quantity.trim();
        } else {
          values['rework_lot'] = draft.source.id;
          values['bag_count'] = draft.bagCount;
          values['actual_quantity'] = draft.actualQuantity?.trim();
        }
        if (!draft.isBulk) {
          values['weight_image'] = await MultipartFile.fromFile(
            draft.weightImagePath!,
          );
        }
        await _remote.deliver(orderId, FormData.fromMap(values));
        return true;
      });

  @override
  Future<ApiResult<bool>> consume(
    int orderId,
    MaterialConsumptionDraft draft,
  ) => _validated(orderId > 0 && draft.isValid, () async {
    await _remote.consume(orderId, {
      'material_requirement': draft.requirementId,
      'silo': draft.siloId,
      'quantity': draft.quantity.trim(),
      'unit': draft.unit,
      if (draft.notes?.trim().isNotEmpty ?? false) 'notes': draft.notes!.trim(),
    });
    return true;
  });

  @override
  Future<ApiResult<bool>> reverseConsumption(
    int orderId,
    int consumptionId, {
    required String quantity,
    required String unit,
    required String reason,
  }) => _validated(
    orderId > 0 &&
        consumptionId > 0 &&
        (double.tryParse(quantity) ?? 0) > 0 &&
        (unit == 'kg' || unit == 'ton') &&
        reason.trim().isNotEmpty,
    () async {
      await _remote.reverseConsumption(orderId, consumptionId, {
        'quantity': quantity.trim(),
        'unit': unit,
        'reason': reason.trim(),
      });
      return true;
    },
  );

  @override
  Future<ApiResult<bool>> executeAction(
    int orderId,
    String action, {
    Map<String, dynamic>? data,
  }) => _validated(orderId > 0 && _allowedActions.contains(action), () async {
    await _remote.executeAction(orderId, action, data ?? const {});
    return true;
  });

  Future<ApiResult<T>> _validated<T>(
    bool valid,
    Future<T> Function() request,
  ) => valid
      ? _execute(request)
      : Future.value(
          const ApiFailure(
            Failure(
              code: FailureCode.validation,
              messageKey: 'failureValidation',
            ),
          ),
        );

  Future<ApiResult<T>> _execute<T>(Future<T> Function() request) async {
    if (!_env.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }
    if (!await _connection.hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }
    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_errors.handle(error));
    }
  }
}

const _allowedActions = {
  'start-production',
  'stop-production',
  'resume-production',
  'change-formula',
  'receive-finished-batch',
  'complete',
  'cancel',
  'abort',
};

ProductionWorkflowOrder _order(Map<String, dynamic> json) {
  final phases = _maps(json['phases']).map(_phase).toList(growable: false);
  return ProductionWorkflowOrder(
    id: _int(json['id']) ?? 0,
    orderNo: _text(json['order_no']),
    productId: _int(json['product']) ?? 0,
    productName: _text(json['product_name_display']),
    formulaId: _int(json['formula']) ?? 0,
    formulaName: _text(json['formula_name']),
    productionLineId: _int(json['production_line']) ?? 0,
    productionLineName: _display(json['production_line_detail']),
    warehouseId: _int(json['warehouse_finished_goods']) ?? 0,
    warehouseName: _display(json['warehouse_finished_goods_detail']),
    plannedQuantityKg: _text(json['planned_quantity_kg']),
    status: _text(json['status']),
    runtimeStatus: _text(json['runtime_status']),
    totalDeliveredKg: _text(json['total_delivered_kg']),
    totalConsumedKg: _text(json['total_consumed_kg']),
    actualRunningSeconds: _int(json['actual_running_seconds']) ?? 0,
    phases: phases,
    silos: _maps(json['line_silo_balances'])
        .map(
          (item) => ProductionSiloBalance(
            id: _int(item['id']) ?? 0,
            code: _text(item['code']),
            name: _text(item['name']),
            rawMaterialId: _int(item['current_raw_material']),
            availableQuantityKg: _text(item['available_quantity_kg']),
          ),
        )
        .toList(growable: false),
    deliveries: _maps(
      json['material_deliveries'],
    ).map(_delivery).toList(growable: false),
    consumptions: _maps(
      json['material_consumptions'],
    ).map(_consumption).toList(growable: false),
  );
}

ProductionPhase _phase(Map<String, dynamic> json) => ProductionPhase(
  id: _int(json['id']) ?? 0,
  sequence: _int(json['sequence']) ?? 0,
  formulaId: _int(json['formula']) ?? 0,
  formulaCode: _text(json['formula_code']),
  formulaVersion: _int(json['formula_version']) ?? 0,
  plannedInputKg: _text(json['planned_material_input_kg']),
  startedAt: _date(json['started_at']),
  endedAt: _date(json['ended_at']),
  requirements: _maps(json['material_requirements'])
      .map(
        (item) => ProductionRequirement(
          id: _int(item['id']) ?? 0,
          rawMaterialId: _int(item['raw_material']) ?? 0,
          rawMaterialName: _text(item['raw_material_name']),
          requiredQuantityKg: _text(item['required_quantity_kg']),
        ),
      )
      .toList(growable: false),
);

ProductionDelivery _delivery(Map<String, dynamic> json) => ProductionDelivery(
  id: _int(json['id']) ?? 0,
  requirementId: _int(json['material_requirement']) ?? 0,
  siloId: _int(json['silo']) ?? 0,
  sourceLabel: _sourceLabel(json['source_detail']),
  deliveredQuantityKg: _text(json['delivered_quantity_kg']),
  sourceBagCount: _int(json['source_bag_count']),
  nominalQuantityKg: _nullableText(json['nominal_source_quantity_kg']),
  varianceWarning: json['variance_warning'] == true,
  recordedAt: _date(json['recorded_at']),
);

ProductionConsumption _consumption(Map<String, dynamic> json) {
  final detail = json['requirement_detail'];
  String rawName = '';
  if (detail is Map && detail['raw_material'] is Map) {
    rawName = _text((detail['raw_material'] as Map)['name']);
  }
  return ProductionConsumption(
    id: _int(json['id']) ?? 0,
    requirementId: _int(json['material_requirement']) ?? 0,
    siloId: _int(json['silo']) ?? 0,
    rawMaterialName: rawName,
    consumedQuantityKg: _text(json['consumed_quantity_kg']),
    reversesConsumptionId: _int(json['reverses_consumption']),
    varianceWarning: json['variance_warning'] == true,
    recordedAt: _date(json['recorded_at']),
  );
}

EligibleMaterialSource _eligible(Map<String, dynamic> json) =>
    EligibleMaterialSource(
      id: _int(json['id']) ?? 0,
      sourceType: _text(json['source_type']),
      label: _display(json['source_detail']),
      rawMaterialName: _text(json['raw_material_name']),
      receiptBatchCode: _text(json['receipt_batch_code']),
      supplierLotNo: _text(json['supplier_lot_no']),
      availableQuantityKg: _text(json['available_quantity_kg']),
      availableBags: _int(json['available_bags']),
      handlingMode: _text(json['handling_mode']),
    );

ProductionLookup _lookup(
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
    id: _int(json['id']) ?? 0,
    label: label,
    subtitle: _nullableText(json['short_code'] ?? json['code']),
  );
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw const FormatException('Expected object response');
}

List<Map<String, dynamic>> _items(Object? value) {
  final source = value is Map ? value['results'] : value;
  return _maps(source);
}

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

int? _int(Object? value) => switch (value) {
  int value => value,
  String value => int.tryParse(value),
  _ => null,
};
String _text(Object? value) => value?.toString().trim() ?? '';
String? _nullableText(Object? value) {
  final text = _text(value);
  return text.isEmpty ? null : text;
}

DateTime? _date(Object? value) => DateTime.tryParse(_text(value));
