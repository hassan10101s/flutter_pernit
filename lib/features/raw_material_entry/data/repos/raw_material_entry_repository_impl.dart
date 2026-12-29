import '../models/raw_material_entry_lookup_model.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/connection_checker.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';
import '../../domain/entities/inventory_workflow.dart';
import '../../domain/entities/raw_material_workflow.dart';
import '../../domain/repos/raw_material_entry_repository.dart';
import '../datasources/raw_material_entry_remote_data_source.dart';

class RawMaterialEntryRepositoryImpl
    implements
        RawMaterialEntryRepository,
        FilteredRawMaterialEntryRepository,
        RawMaterialReceivingRepository {
  final RawMaterialEntryRemoteDataSource _remoteDataSource;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _apiErrorHandler;
  final EnvConfig _envConfig;

  const RawMaterialEntryRepositoryImpl(
    this._remoteDataSource,
    this._connectionChecker,
    this._apiErrorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<List<RawMaterialEntry>>> fetchEntries({
    RawMaterialEntryStatus? status,
  }) {
    return fetchFilteredEntries(status: status);
  }

  @override
  Future<ApiResult<List<RawMaterialEntry>>> fetchFilteredEntries({
    RawMaterialEntryStatus? status,
    bool pending = false,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) async {
    final guard = await _ensureReady<List<RawMaterialEntry>>();
    if (guard != null) {
      return guard;
    }

    try {
      final models = await _remoteDataSource.fetchFilteredEntries(
        status: status,
        pending: pending,
        createdAfter: createdAfter,
        createdBefore: createdBefore,
      );
      return ApiSuccess([for (final model in models) model.toEntity()]);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchRawMaterials({
    String? search,
  }) async {
    return _fetchLookup(
      () => _remoteDataSource.fetchRawMaterials(search: search),
    );
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchProducts({String? search}) async {
    return _fetchLookup(() => _remoteDataSource.fetchProducts(search: search));
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchWarehouses({
    String? search,
  }) async {
    return _fetchLookup(
      () => _remoteDataSource.fetchWarehouses(search: search),
    );
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchPurchaseOrderDetails({
    String? search,
  }) async {
    return _fetchLookup(
      () => _remoteDataSource.fetchPurchaseOrderDetails(search: search),
    );
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchDrivers({String? search}) async {
    return _fetchLookup(() => _remoteDataSource.fetchDrivers(search: search));
  }

  @override
  Future<ApiResult<RawMaterialEntryLookups>> fetchLookups() async {
    final guard = await _ensureReady<RawMaterialEntryLookups>();
    if (guard != null) {
      return guard;
    }

    try {
      final results = await Future.wait([
        _remoteDataSource.fetchPurchaseOrderDetails(),
        // The driver directory is optional. A failed lookup must not hide order lines.
        _remoteDataSource
            .fetchDrivers()
            .timeout(const Duration(seconds: 3))
            .catchError((Object _) => <LookupOptionModel>[]),
      ]);

      return ApiSuccess(
        RawMaterialEntryLookups(
          purchaseOrderDetails: results[0],
          drivers: results[1],
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialEntry>> createEntry(
    RawMaterialEntryDraft draft,
  ) async {
    final guard = await _ensureReady<RawMaterialEntry>();
    if (guard != null) {
      return guard;
    }

    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      final model = await _remoteDataSource.createEntry(draft);
      return ApiSuccess(model.toEntity());
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialEntryPage>> fetchWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    required int page,
  }) async {
    return fetchFilteredWorkflowEntries(
      status: status,
      isInStock: isInStock,
      page: page,
    );
  }

  @override
  Future<ApiResult<RawMaterialEntryPage>> fetchFilteredWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  }) async {
    final guard = await _ensureReady<RawMaterialEntryPage>();
    if (guard != null) {
      return guard;
    }

    try {
      final model = await _remoteDataSource.fetchFilteredWorkflowEntries(
        status: status,
        isInStock: isInStock,
        createdAfter: createdAfter,
        createdBefore: createdBefore,
        page: page,
      );
      return ApiSuccess(model.toEntity());
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialSample>> takeSample(int batchId) async {
    final guard = await _ensureReady<RawMaterialSample>();
    if (guard != null) {
      return guard;
    }
    if (batchId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      return ApiSuccess(await _remoteDataSource.takeSample(batchId));
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialSamplePage>> fetchSamples({
    int? batchId,
    required int page,
  }) async {
    final guard = await _ensureReady<RawMaterialSamplePage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchSamples(batchId: batchId, page: page),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialAnalysisWorkspace>> fetchAnalysisWorkspace(
    int sampleId,
  ) async {
    final guard = await _ensureReady<RawMaterialAnalysisWorkspace>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchAnalysisWorkspace(sampleId),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialAnalysisWorkspace>> submitAnalysis({
    required int sampleId,
    required RawMaterialAnalysisSubmission submission,
  }) async {
    final guard = await _ensureReady<RawMaterialAnalysisWorkspace>();
    if (guard != null) {
      return guard;
    }
    if (sampleId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.submitAnalysis(sampleId, submission),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> submitQualityDecision({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  }) async {
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }

    try {
      await _remoteDataSource.submitQualityDecision(
        batchId: batchId,
        decision: decision,
        comments: comments,
      );
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> recordActualWeight({
    required int batchId,
    required double measuredQuantity,
    required String measuredImagePath,
  }) async {
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }
    if (batchId <= 0 ||
        measuredQuantity <= 0 ||
        measuredImagePath.trim().isEmpty) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      await _remoteDataSource.recordActualWeight(
        batchId: batchId,
        measuredQuantity: measuredQuantity,
        measuredImagePath: measuredImagePath,
      );
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<WorkflowInfo>> fetchReceivingWorkflow(int batchId) async {
    final guard = await _ensureReady<WorkflowInfo>();
    if (guard != null) {
      return guard;
    }
    if (batchId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    try {
      final workflow = await _remoteDataSource.fetchReceivingWorkflow(batchId);
      return ApiSuccess(workflow.toEntity());
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> releaseVehicle(int batchId) async {
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }
    if (batchId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    try {
      await _remoteDataSource.releaseVehicle(batchId: batchId);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<List<LookupOption>>> fetchStorageSilos(
    int? warehouseId,
  ) async {
    if (warehouseId != null && warehouseId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    return _fetchLookup(
      () => _remoteDataSource.fetchStorageSilos(warehouseId: warehouseId),
    );
  }

  @override
  Future<ApiResult<bool>> recordStorage(RawMaterialStorageDraft draft) async {
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    try {
      await _remoteDataSource.recordStorage(draft);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialStockPage>> fetchRawMaterialStock({
    required int page,
  }) async {
    final guard = await _ensureReady<RawMaterialStockPage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchRawMaterialStock(page: page),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialStockMovementPage>>
  fetchRawMaterialStockMovements({
    required int inventoryRawMaterialId,
    required int page,
  }) async {
    if (inventoryRawMaterialId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    final guard = await _ensureReady<RawMaterialStockMovementPage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchRawMaterialStockMovements(
          inventoryRawMaterialId: inventoryRawMaterialId,
          page: page,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<RawMaterialStockMovement>> createRawMaterialStockMovement(
    RawMaterialStockMovementDraft draft,
  ) async {
    final guard = await _ensureReady<RawMaterialStockMovement>();
    if (guard != null) {
      return guard;
    }
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.createRawMaterialStockMovement(draft),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductStockPage>> fetchProductStock({
    required int page,
  }) async {
    final guard = await _ensureReady<ProductStockPage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(await _remoteDataSource.fetchProductStock(page: page));
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductStockMovementPage>> fetchProductStockMovements({
    required int inventoryProductId,
    required int page,
  }) async {
    if (inventoryProductId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    final guard = await _ensureReady<ProductStockMovementPage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchProductStockMovements(
          inventoryProductId: inventoryProductId,
          page: page,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductStockMovement>> createProductStockMovement(
    ProductStockMovementDraft draft,
  ) async {
    final guard = await _ensureReady<ProductStockMovement>();
    if (guard != null) {
      return guard;
    }
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.createProductStockMovement(draft),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductStockItem>> addProductStock(
    ProductStockDraft draft,
  ) async {
    final guard = await _ensureReady<ProductStockItem>();
    if (guard != null) {
      return guard;
    }
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      return ApiSuccess(await _remoteDataSource.addProductStock(draft));
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionStockReceiveCandidatePage>>
  fetchProductionStockReceiveCandidates({required int page}) async {
    final guard = await _ensureReady<ProductionStockReceiveCandidatePage>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchProductionStockReceiveCandidates(
          page: page,
        ),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<ProductionStockReceiveDetail>> fetchProductionReceiveDetail(
    ProductionStockReceiveCandidate candidate,
  ) async {
    if (candidate.sampleId <= 0) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    final guard = await _ensureReady<ProductionStockReceiveDetail>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(
        await _remoteDataSource.fetchProductionReceiveDetail(candidate),
      );
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  @override
  Future<ApiResult<bool>> receiveProductionFinishedGoods(
    ProductionFinishedGoodsReceiveDraft draft,
  ) async {
    final guard = await _ensureReady<bool>();
    if (guard != null) {
      return guard;
    }
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }

    try {
      await _remoteDataSource.receiveProductionFinishedGoods(draft);
      return const ApiSuccess(true);
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<List<LookupOption>>> _fetchLookup(
    Future<List<LookupOption>> Function() request,
  ) async {
    final guard = await _ensureReady<List<LookupOption>>();
    if (guard != null) {
      return guard;
    }

    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_apiErrorHandler.handle(error));
    }
  }

  Future<ApiFailure<T>?> _ensureReady<T>() async {
    if (!_envConfig.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }

    final hasConnection = await _connectionChecker.hasConnection;
    if (!hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }

    return null;
  }
}
