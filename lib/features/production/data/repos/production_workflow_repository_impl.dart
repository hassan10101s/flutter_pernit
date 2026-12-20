import 'package:dio/dio.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/data/models/workflow_info_model.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/connection_checker.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../../domain/production_domain.dart';
import '../../domain/production_workflow_domain.dart';
import '../datasources/production_workflow_remote_data_source.dart';
import '../models/production_workflow_mappers.dart';

const _allowedActions = {
  'finish-run',
  'start-production',
  'stop-production',
  'resume-production',
  'change-formula',
  'receive-finished-batch',
  'receive-bulk',
  'complete',
  'cancel',
  'abort',
};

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
      _validated(id > 0, () async => parseOrder(await _remote.getOrder(id)));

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
    () async => parseOrder(
      await _remote.createOrder({
        'product': draft.productId,
        'formula': draft.formulaId,
        'planned_quantity': draft.plannedQuantity.trim(),
        'planned_unit': draft.plannedUnit,
        'output_mode': draft.outputMode,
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
    String? warehouseType,
  }) => _execute(() async {
    final values = await _remote.searchLookups(
      type,
      search: search,
      productId: productId,
      warehouseType: warehouseType,
    );
    final lookups = values
        .map((json) => parseLookup(json, type))
        .where((item) => item.id > 0 && item.label.isNotEmpty);
    if (type != ProductionWorkflowLookupType.packageSpecs) {
      return lookups.toList(growable: false);
    }
    // The product-package-specs list endpoint ignores the `product` and
    // `is_active` query filters, so it returns every product's specs.
    // Sending another product's spec to receive-finished-batch fails
    // server validation (400), therefore keep only this product's
    // active specs here before the UI defaults to the first choice.
    return lookups
        .where(
          (item) =>
              (productId == null ||
                  item.metadata['product'] == productId.toString()) &&
              item.metadata['is_active'] != 'false',
        )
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
    final values = parseItems(payload);
    return PaginatedPage(
      items: values.map(parseEligibleSource).toList(growable: false),
      page: page,
      totalCount: parseInt(payload['count']) ?? values.length,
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
        final form = await _deliveryForm(draft, {
          'material_requirement': draft.requirementId,
          'silo': draft.siloId,
        });
        await _remote.deliver(orderId, form);
        return true;
      });

  @override
  Future<ApiResult<bool>> loadSiloMaterial(
    int materialId,
    MaterialDeliveryDraft draft,
    String key,
  ) => _validated(materialId > 0 && draft.isValidLoad, () async {
    final form = await _deliveryForm(draft, {'raw_material': materialId});
    await _remote.loadSiloMaterial(draft.siloId, form, key);
    return true;
  });

  @override
  Future<ApiResult<List<EligibleMaterialSource>>> loadStandaloneSources(
    int siloId,
    int materialId,
  ) => _validated(siloId > 0 && materialId > 0, () async {
    final sources = <EligibleMaterialSource>[];
    var page = 1;
    while (true) {
      final payload = await _remote.getStandaloneSources(
        siloId,
        materialId,
        page++,
      );
      sources.addAll(parseItems(payload).map(parseEligibleSource));
      if (payload['next'] == null) return sources;
    }
  });

  @override
  Future<ApiResult<ProductionMaterialAvailability>> checkMaterialAvailability(
    int orderId,
    int requirementId,
  ) => _validated(orderId > 0 && requirementId > 0, () async {
    final response = await _remote.getMaterialAvailability(
      orderId,
      requirementId,
    );
    return (
      requiredKg: response['required_kg'].toString(),
      warehouseKg: response['warehouse_kg'].toString(),
      lineSiloKg: response['line_silo_kg'].toString(),
      availableKg: response['available_kg'].toString(),
      sufficient: response['sufficient'] == true,
    );
  });

  Future<FormData> _deliveryForm(
    MaterialDeliveryDraft draft,
    Map<String, dynamic> context,
  ) async {
    final values = <String, dynamic>{
      ...context,
      'unit': draft.unit,
      if (draft.notes?.trim().isNotEmpty ?? false) 'notes': draft.notes!.trim(),
    };
    if (draft.source.sourceType == 'received_raw_material') {
      values['received_raw_material'] = draft.source.id;
      values['quantity'] = draft.quantity.trim();
    } else if (draft.isBulk) {
      values['source_warehouse'] =
          draft.source.sourceWarehouseId ?? draft.source.id;
      if (draft.source.sourceStorageSiloId case final sourceSilo?) {
        values['source_storage_silo'] = sourceSilo;
      }
      values['quantity'] = draft.quantity.trim();
    } else {
      values['rework_lot'] = draft.source.id;
      values['bag_count'] = draft.bagCount;
      values['actual_quantity'] = draft.actualQuantity?.trim();
    }
    // صورة الميزان اختيارية: تُرفق فقط إن التقطها المستخدم.
    if (!draft.isBulk && (draft.weightImagePath?.trim().isNotEmpty ?? false)) {
      values['weight_image'] = await MultipartFile.fromFile(
        draft.weightImagePath!,
      );
    }
    return FormData.fromMap(values);
  }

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

  @override
  Future<ApiResult<PackingBoard>> packingBoard() =>
      _execute(() async => parsePacking(await _remote.getPacking()));
  @override
  Future<ApiResult<List<PackingEvent>>> packingHistory(int id) => _execute(
    () async => parsePackingEvents(await _remote.getPacking(id: id)),
  );
  @override
  Future<ApiResult<bool>> packingWrite(
    int? id,
    String action,
    Map<String, dynamic> data,
    String key,
  ) => _validated(
    id == null
        ? action == 'create'
        : id > 0 && {'fill', 'discharge'}.contains(action),
    () async {
      await _remote.postPacking(id, action, data, key);
      return true;
    },
  );
  @override
  Future<ApiResult<List<MaterialStockOrigin>>> loadOrigins({
    required bool returned,
  }) => _execute(() async {
    final result = <MaterialStockOrigin>[];
    var page = 1;
    while (true) {
      final payload = await _remote.getOrigins(
        returned: returned,
        page: page++,
      );
      for (final item in parseItems(payload)) {
        final packages = parseInt(item['available_bags']);
        final unitKg =
            double.tryParse(item['package_weight_kg_snapshot'].toString()) ?? 0;
        String display(String key) =>
            (item[key] as Map?)?['display_name']?.toString() ?? '—';
        result.add((
          id: parseInt(item['id']) ?? 0,
          materialId: parseInt(item['raw_material']),
          name: returned
              ? item['product']?.toString() ?? ''
              : display('raw_material_detail'),
          reference: returned
              ? item['reference']?.toString() ?? ''
              : display('source_batch_detail'),
          warehouse: returned
              ? item['warehouse']?.toString() ?? ''
              : display('warehouse_detail'),
          quantityKg: returned
              ? double.tryParse(item['quantity_kg'].toString()) ?? 0
              : (packages ?? 0) * unitKg,
          packages: returned ? null : packages,
          reason: item['reason']?.toString(),
        ));
      }
      if (payload['next'] == null) return result;
    }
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
