import 'package:dio/dio.dart';

import '../../../../core/pagination/page_payload.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/idempotency_interceptor.dart';
import '../../../../core/data/models/workflow_info_model.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_workflow.dart';
import '../models/inventory_workflow_model.dart';
import '../models/raw_material_entry_lookup_model.dart';
import '../models/raw_material_entry_model.dart';
import '../models/raw_material_workflow_model.dart';

abstract class RawMaterialEntryRemoteDataSource {
  Future<List<RawMaterialEntryModel>> fetchEntries({
    RawMaterialEntryStatus? status,
  });

  Future<List<RawMaterialEntryModel>> fetchFilteredEntries({
    RawMaterialEntryStatus? status,
    bool pending = false,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) {
    return fetchEntries(status: status);
  }

  Future<List<LookupOptionModel>> fetchRawMaterials({String? search});

  Future<List<LookupOptionModel>> fetchProducts({String? search});

  Future<List<LookupOptionModel>> fetchWarehouses({String? search});

  Future<List<LookupOptionModel>> fetchStorageSilos({int? warehouseId});

  Future<List<LookupOptionModel>> fetchPurchaseOrderDetails({String? search});

  Future<List<LookupOptionModel>> fetchDrivers({String? search});

  Future<RawMaterialEntryModel> createEntry(RawMaterialEntryDraft draft);

  Future<RawMaterialEntryPageModel> fetchWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    required int page,
  });

  Future<RawMaterialEntryPageModel> fetchFilteredWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  }) {
    return fetchWorkflowEntries(
      status: status,
      isInStock: isInStock,
      page: page,
    );
  }

  Future<RawMaterialSampleModel> takeSample(int batchId);

  Future<RawMaterialSamplePageModel> fetchSamples({
    int? batchId,
    required int page,
  });

  Future<RawMaterialAnalysisWorkspaceModel> fetchAnalysisWorkspace(
    int sampleId,
  );

  Future<RawMaterialAnalysisWorkspaceModel> submitAnalysis(
    int sampleId,
    RawMaterialAnalysisSubmission submission,
  );

  Future<void> submitQualityDecision({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  });

  Future<void> recordActualWeight({
    required int batchId,
    required double measuredQuantity,
    required String measuredImagePath,
  });

  Future<void> recordStorage(RawMaterialStorageDraft draft);

  Future<void> releaseVehicle({required int batchId});

  Future<WorkflowInfoModel> fetchReceivingWorkflow(int batchId);

  Future<RawMaterialStockPageModel> fetchRawMaterialStock({required int page});

  Future<RawMaterialStockMovementPageModel> fetchRawMaterialStockMovements({
    required int inventoryRawMaterialId,
    required int page,
  });

  Future<RawMaterialStockMovementModel> createRawMaterialStockMovement(
    RawMaterialStockMovementDraft draft,
  );

  Future<ProductStockPageModel> fetchProductStock({required int page});

  Future<ProductStockMovementPageModel> fetchProductStockMovements({
    required int inventoryProductId,
    required int page,
  });

  Future<ProductStockMovementModel> createProductStockMovement(
    ProductStockMovementDraft draft,
  );

  Future<ProductStockItemModel> addProductStock(ProductStockDraft draft);

  Future<ProductionStockReceiveCandidatePageModel>
  fetchProductionStockReceiveCandidates({required int page});

  Future<ProductionStockReceiveDetailModel> fetchProductionReceiveDetail(
    ProductionStockReceiveCandidate candidate,
  );

  Future<void> receiveProductionFinishedGoods(
    ProductionFinishedGoodsReceiveDraft draft,
  );
}

class DioRawMaterialEntryRemoteDataSource
    implements RawMaterialEntryRemoteDataSource {
  final Dio _dio;
  CancelToken? _storageSilosCancelToken;
  CancelToken? _entriesCancelToken;
  CancelToken? _workflowEntriesCancelToken;
  CancelToken? _sampleCancelToken;
  CancelToken? _workspaceCancelToken;
  CancelToken? _rawStockCancelToken;
  CancelToken? _productStockCancelToken;
  CancelToken? _rawMovementCancelToken;
  CancelToken? _productMovementCancelToken;
  CancelToken? _productionReceiveCancelToken;
  CancelToken? _productionReceiveDetailCancelToken;

  DioRawMaterialEntryRemoteDataSource(this._dio);

  @override
  Future<List<RawMaterialEntryModel>> fetchEntries({
    RawMaterialEntryStatus? status,
  }) {
    return fetchFilteredEntries(status: status);
  }

  @override
  Future<List<RawMaterialEntryModel>> fetchFilteredEntries({
    RawMaterialEntryStatus? status,
    bool pending = false,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) async {
    _entriesCancelToken?.cancel();
    _entriesCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.receivedRawMaterials,
      queryParameters: {
        'ordering': '-created_at',
        if (status != null) 'status': status.apiValue,
        if (pending) 'is_qc_done': false,
        if (createdAfter != null)
          'created_at_after': createdAfter.toUtc().toIso8601String(),
        if (createdBefore != null)
          'created_at_before': createdBefore.toUtc().toIso8601String(),
      },
      cancelToken: _entriesCancelToken,
    );

    return _modelsFromPayload(response.data, RawMaterialEntryModel.fromJson);
  }

  @override
  Future<List<LookupOptionModel>> fetchRawMaterials({String? search}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.rawMaterials,
      queryParameters: _lookupQuery(search, ordering: 'name'),
    );

    return _modelsFromPayload(response.data, LookupOptionModel.rawMaterial);
  }

  @override
  Future<List<LookupOptionModel>> fetchProducts({String? search}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.products,
      queryParameters: _lookupQuery(search, ordering: 'name'),
    );

    return _modelsFromPayload(response.data, LookupOptionModel.product);
  }

  @override
  Future<List<LookupOptionModel>> fetchWarehouses({String? search}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.warehouses,
      queryParameters: _lookupQuery(search, ordering: 'name'),
    );

    return _modelsFromPayload(response.data, LookupOptionModel.warehouse);
  }

  @override
  Future<List<LookupOptionModel>> fetchStorageSilos({int? warehouseId}) async {
    _storageSilosCancelToken?.cancel();
    final cancelToken = CancelToken();
    _storageSilosCancelToken = cancelToken;
    final silos = <LookupOptionModel>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<dynamic>(
        ApiConstants.rawMaterialStorageSilos,
        queryParameters: {
          'ordering': 'name',
          'page': page,
          'warehouse': ?warehouseId,
        },
        cancelToken: cancelToken,
      );
      final payload = pageFromPayload(response.data);
      silos.addAll(payload.items.map(LookupOptionModel.storageSilo));
      if (!payload.hasMore) {
        return silos;
      }
      page += 1;
    }
  }

  @override
  Future<List<LookupOptionModel>> fetchPurchaseOrderDetails({
    String? search,
  }) async {
    final details = <LookupOptionModel>[];
    var page = 1;
    while (true) {
      final response = await _dio.get<dynamic>(
        ApiConstants.purchaseOrderDetails,
        queryParameters: {
          ..._lookupQuery(search, ordering: '-created_at,-id'),
          'purchase_order_is_closed': false,
          'available_for_receiving': true,
          'page': page,
        },
      );
      final payload = pageFromPayload(response.data);
      details.addAll(
        payload.items
            .map(LookupOptionModel.purchaseOrderDetail)
            .where(_hasRemainingQuantity),
      );
      if (!payload.hasMore) {
        return details;
      }
      page += 1;
    }
  }

  bool _hasRemainingQuantity(LookupOption option) {
    final raw = option.availableQuantity?.trim();
    if (raw == null || raw.isEmpty) {
      return true;
    }
    final parsed = double.tryParse(raw);
    return parsed == null || parsed > 0;
  }

  @override
  Future<List<LookupOptionModel>> fetchDrivers({String? search}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.allDrivers,
      queryParameters: _lookupQuery(search),
    );
    final values = _listFromPayload(response.data);

    return [
      for (var index = 0; index < values.length; index += 1)
        LookupOptionModel.driver(values[index], fallbackIndex: index),
    ];
  }

  @override
  Future<RawMaterialEntryModel> createEntry(RawMaterialEntryDraft draft) async {
    final createResponse = await _dio.post<dynamic>(
      ApiConstants.receivedRawMaterials,
      data: _draftToJson(draft),
      options: Options(extra: {IdempotencyInterceptor.requiredExtraKey: true}),
    );
    final created = _mapFromPayload(createResponse.data);
    final batchId = _readInt(created['id']);
    if (batchId == null || batchId <= 0) {
      throw DioException(
        requestOptions: createResponse.requestOptions,
        response: createResponse,
        message: 'Receipt creation response is missing id.',
      );
    }
    return RawMaterialEntryModel.fromJson(created);
  }

  @override
  Future<RawMaterialEntryPageModel> fetchWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    required int page,
  }) {
    return fetchFilteredWorkflowEntries(
      status: status,
      isInStock: isInStock,
      page: page,
    );
  }

  @override
  Future<RawMaterialEntryPageModel> fetchFilteredWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  }) async {
    _workflowEntriesCancelToken?.cancel();
    _workflowEntriesCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.receivedRawMaterials,
      queryParameters: {
        'ordering': '-updated_at',
        'page': page,
        'status': ?status?.apiValue,
        'is_in_stock': ?isInStock,
        if (createdAfter != null)
          'created_at_after': createdAfter.toUtc().toIso8601String(),
        if (createdBefore != null)
          'created_at_before': createdBefore.toUtc().toIso8601String(),
      },
      cancelToken: _workflowEntriesCancelToken,
    );

    return RawMaterialEntryPageModel.fromJson(response.data, page: page);
  }

  @override
  Future<RawMaterialSampleModel> takeSample(int batchId) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.rawMaterialLabSamples,
      data: {'received_raw_material': batchId},
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return RawMaterialSampleModel.fromJson(_mapFromPayload(response.data));
  }

  @override
  Future<RawMaterialSamplePageModel> fetchSamples({
    int? batchId,
    required int page,
  }) async {
    _sampleCancelToken?.cancel();
    _sampleCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.rawMaterialLabSamples,
      queryParameters: {
        'ordering': '-created_at',
        'page': page,
        'received_raw_material': ?batchId,
      },
      cancelToken: _sampleCancelToken,
    );
    return RawMaterialSamplePageModel.fromJson(response.data, page: page);
  }

  @override
  Future<RawMaterialAnalysisWorkspaceModel> fetchAnalysisWorkspace(
    int sampleId,
  ) async {
    _workspaceCancelToken?.cancel();
    _workspaceCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.rawMaterialAnalysisWorkspace(sampleId),
      cancelToken: _workspaceCancelToken,
    );
    return RawMaterialAnalysisWorkspaceModel.fromJson(
      _mapFromPayload(response.data),
    );
  }

  @override
  Future<RawMaterialAnalysisWorkspaceModel> submitAnalysis(
    int sampleId,
    RawMaterialAnalysisSubmission submission,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.rawMaterialAnalysisWorkspace(sampleId),
      data: {
        'chemical_results': [
          for (final result in submission.chemicalResults)
            {'parameter': result.parameterId, 'value': result.value},
        ],
        'physical_results': [
          for (final result in submission.physicalResults)
            {'physical_parameter': result.parameterId, 'value': result.value},
        ],
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return RawMaterialAnalysisWorkspaceModel.fromJson(
      _mapFromPayload(response.data),
    );
  }

  @override
  Future<void> submitQualityDecision({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  }) async {
    await _dio.post<dynamic>(
      ApiConstants.receivedRawMaterialAction(batchId, 'create-quality-check'),
      data: {
        'status': decision.apiValue,
        if (_hasText(comments)) 'comments': comments!.trim(),
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  @override
  Future<void> recordActualWeight({
    required int batchId,
    required double measuredQuantity,
    required String measuredImagePath,
  }) async {
    final detailResponse = await _dio.get<dynamic>(
      '${ApiConstants.receivedRawMaterials}$batchId/',
    );
    final detail = _mapFromPayload(detailResponse.data);
    final rawUnit = detail['entered_unit']?.toString().trim().toLowerCase();
    final unit = rawUnit == null || rawUnit.isEmpty ? null : rawUnit;
    if (unit != 'kg' && unit != 'ton') {
      throw DioException(
        requestOptions: detailResponse.requestOptions,
        response: detailResponse,
        message: 'The received batch has no supported mass unit.',
      );
    }
    await _dio.post<dynamic>(
      ApiConstants.receivedRawMaterialAction(batchId, 'record-weight'),
      data: FormData.fromMap({
        'quantity': measuredQuantity.toString(),
        'unit': unit,
        'measured_image': await MultipartFile.fromFile(measuredImagePath),
      }),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  @override
  Future<void> recordStorage(RawMaterialStorageDraft draft) async {
    final expiryDate = draft.expiryDate;
    await _dio.post<dynamic>(
      ApiConstants.receivedRawMaterialAction(draft.batchId, 'record-storage'),
      data: {
        'warehouse': draft.warehouseId,
        if (draft.storageSiloId != null) 'storage_silo': draft.storageSiloId,
        'supplier_lot_no': draft.supplierLotNo.trim(),
        if (expiryDate != null)
          'expiry_date':
              '${expiryDate.year.toString().padLeft(4, '0')}-'
              '${expiryDate.month.toString().padLeft(2, '0')}-'
              '${expiryDate.day.toString().padLeft(2, '0')}',
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  @override
  Future<void> releaseVehicle({required int batchId}) async {
    await _dio.post<dynamic>(
      ApiConstants.receivedRawMaterialAction(batchId, 'release-vehicle'),
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  @override
  Future<WorkflowInfoModel> fetchReceivingWorkflow(int batchId) async {
    final response = await _dio.get<dynamic>(
      '${ApiConstants.receivedRawMaterials}$batchId/workflow/',
    );
    return WorkflowInfoModel.fromJson(_mapFromPayload(response.data));
  }

  @override
  Future<RawMaterialStockPageModel> fetchRawMaterialStock({
    required int page,
  }) async {
    _rawStockCancelToken?.cancel();
    _rawStockCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.rawMaterialInventory,
      queryParameters: {
        'ordering': 'warehouse__name,raw_material__name',
        'page': page,
      },
      cancelToken: _rawStockCancelToken,
    );
    return RawMaterialStockPageModel.fromJson(response.data, page: page);
  }

  @override
  Future<RawMaterialStockMovementPageModel> fetchRawMaterialStockMovements({
    required int inventoryRawMaterialId,
    required int page,
  }) async {
    _rawMovementCancelToken?.cancel();
    _rawMovementCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.rawMaterialInventoryMovements,
      queryParameters: {
        'ordering': '-created_at',
        'page': page,
        'inventory_raw_material': inventoryRawMaterialId,
      },
      cancelToken: _rawMovementCancelToken,
    );
    return RawMaterialStockMovementPageModel.fromJson(
      response.data,
      page: page,
    );
  }

  @override
  Future<RawMaterialStockMovementModel> createRawMaterialStockMovement(
    RawMaterialStockMovementDraft draft,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.rawMaterialInventoryMovements,
      data: {
        'inventory_raw_material': draft.inventoryRawMaterialId,
        'move_type': draft.moveType.apiValue,
        'quantity': draft.quantity.toString(),
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return RawMaterialStockMovementModel.fromJson(
      _mapFromPayload(response.data),
    );
  }

  @override
  Future<ProductStockPageModel> fetchProductStock({required int page}) async {
    _productStockCancelToken?.cancel();
    _productStockCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productInventory,
      queryParameters: {
        'ordering': 'warehouse__name,product__name',
        'page': page,
      },
      cancelToken: _productStockCancelToken,
    );
    return ProductStockPageModel.fromJson(response.data, page: page);
  }

  @override
  Future<ProductStockMovementPageModel> fetchProductStockMovements({
    required int inventoryProductId,
    required int page,
  }) async {
    _productMovementCancelToken?.cancel();
    _productMovementCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productInventoryMovements,
      queryParameters: {
        'ordering': '-created_at',
        'page': page,
        'inventory_product': inventoryProductId,
      },
      cancelToken: _productMovementCancelToken,
    );
    return ProductStockMovementPageModel.fromJson(response.data, page: page);
  }

  @override
  Future<ProductStockMovementModel> createProductStockMovement(
    ProductStockMovementDraft draft,
  ) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.productInventoryMovements,
      data: {
        'inventory_product_id': draft.inventoryProductId,
        'move_type': draft.moveType.apiValue,
        'quantity': draft.quantity.toString(),
        'reference_type': 'manual_inventory',
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductStockMovementModel.fromJson(_mapFromPayload(response.data));
  }

  @override
  Future<ProductStockItemModel> addProductStock(ProductStockDraft draft) async {
    final response = await _dio.post<dynamic>(
      ApiConstants.addProductStock,
      data: {
        'product': draft.productId,
        'warehouse': draft.warehouseId,
        'quantity': draft.quantity.toString(),
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
    return ProductStockItemModel.fromJson(_mapFromPayload(response.data));
  }

  @override
  Future<ProductionStockReceiveCandidatePageModel>
  fetchProductionStockReceiveCandidates({required int page}) async {
    _productionReceiveCancelToken?.cancel();
    _productionReceiveCancelToken = CancelToken();
    final response = await _dio.get<dynamic>(
      ApiConstants.productQualityDecisionLines,
      queryParameters: {
        'ordering': '-created_at',
        'page': page,
        'status': 'accepted',
      },
      cancelToken: _productionReceiveCancelToken,
    );
    return ProductionStockReceiveCandidatePageModel.fromJson(
      response.data,
      page: page,
    );
  }

  @override
  Future<ProductionStockReceiveDetailModel> fetchProductionReceiveDetail(
    ProductionStockReceiveCandidate candidate,
  ) async {
    _productionReceiveDetailCancelToken?.cancel();
    _productionReceiveDetailCancelToken = CancelToken();
    final sampleResponse = await _dio.get<dynamic>(
      '${ApiConstants.productionLabSamples}${candidate.sampleId}/',
      cancelToken: _productionReceiveDetailCancelToken,
    );
    final sampleJson = _mapFromPayload(sampleResponse.data);
    final productionOrderId = _readInt(sampleJson['production_order']);
    if (productionOrderId == null || productionOrderId <= 0) {
      throw DioException(
        requestOptions: sampleResponse.requestOptions,
        response: sampleResponse,
        message: 'Missing production_order for production receive candidate',
      );
    }
    final orderResponse = await _dio.get<dynamic>(
      '${ApiConstants.productionOrders}$productionOrderId/',
      cancelToken: _productionReceiveDetailCancelToken,
    );
    return ProductionStockReceiveDetailModel.fromPayload(
      candidate: candidate,
      sampleJson: sampleJson,
      orderJson: _mapFromPayload(orderResponse.data),
    );
  }

  @override
  Future<void> receiveProductionFinishedGoods(
    ProductionFinishedGoodsReceiveDraft draft,
  ) async {
    await _dio.post<dynamic>(
      ApiConstants.productionOrderAction(
        draft.productionOrderId,
        'receive-bulk',
      ),
      data: {
        'accepted_quantity': draft.acceptedQuantity.toString(),
        'rejected_quantity': '0',
        'quarantine_quantity': '0',
        'warehouse': draft.warehouseId,
      },
      options: Options(
        extra: const {IdempotencyInterceptor.requiredExtraKey: true},
      ),
    );
  }

  Map<String, Object?> _lookupQuery(String? search, {String? ordering}) {
    final normalizedSearch = search?.trim();
    final query = <String, Object?>{};
    if (ordering != null) {
      query['ordering'] = ordering;
    }
    if (normalizedSearch != null && normalizedSearch.isNotEmpty) {
      query['search'] = normalizedSearch;
    }
    return query;
  }

  Map<String, dynamic> _draftToJson(RawMaterialEntryDraft draft) {
    return {
      'purchase_order_line': draft.purchaseOrderDetailId,
      'quantity_from_supplier': draft.quantityFromSupplier.toString(),
      'vehicle_no': draft.vehicleNo!.trim(),
      'driver_name': draft.driverName!.trim(),
      'handling_mode': draft.handlingMode.apiValue,
    };
  }

  bool _hasText(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  List<T> _modelsFromPayload<T>(
    Object? payload,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    return [
      for (final value in _listFromPayload(payload))
        if (value is Map<String, dynamic>) fromJson(value),
    ];
  }

  List<dynamic> _listFromPayload(Object? payload) {
    if (payload is List<dynamic>) {
      return payload;
    }

    if (payload is Map<String, dynamic>) {
      final values =
          payload['results'] ??
          payload['data'] ??
          payload['items'] ??
          payload['drivers'];
      if (values is List<dynamic>) {
        return values;
      }

      return [payload];
    }

    return const [];
  }

  Map<String, dynamic> _mapFromPayload(Object? payload) {
    if (payload is Map<String, dynamic>) {
      final data = payload['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return payload;
    }
    return const {};
  }

  int? _readInt(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }
}
