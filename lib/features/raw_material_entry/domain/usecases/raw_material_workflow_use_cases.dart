import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../entities/raw_material_entry.dart';
import '../entities/raw_material_entry_lookup.dart';
import '../entities/inventory_workflow.dart';
import '../entities/raw_material_workflow.dart';
import '../repos/raw_material_entry_repository.dart';

class LoadRawMaterialWorkflowUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialWorkflowUseCase(this._repository);

  Future<ApiResult<RawMaterialEntryPage>> call({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  }) {
    return _repository.fetchFilteredWorkflowEntries(
      status: status,
      isInStock: isInStock,
      createdAfter: createdAfter,
      createdBefore: createdBefore,
      page: page,
    );
  }
}

class TakeRawMaterialSampleUseCase {
  final RawMaterialEntryRepository _repository;

  const TakeRawMaterialSampleUseCase(this._repository);

  Future<ApiResult<RawMaterialSample>> call(int batchId) {
    return _repository.takeSample(batchId);
  }
}

class LoadRawMaterialAnalysisUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialAnalysisUseCase(this._repository);

  Future<ApiResult<RawMaterialAnalysisWorkspace>> call(int sampleId) {
    return _repository.fetchAnalysisWorkspace(sampleId);
  }
}

class LoadRawMaterialSamplesUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialSamplesUseCase(this._repository);

  Future<ApiResult<RawMaterialSamplePage>> call({
    int? batchId,
    required int page,
  }) {
    return _repository.fetchSamples(batchId: batchId, page: page);
  }
}

class SubmitRawMaterialAnalysisUseCase {
  final RawMaterialEntryRepository _repository;

  const SubmitRawMaterialAnalysisUseCase(this._repository);

  Future<ApiResult<RawMaterialAnalysisWorkspace>> call({
    required RawMaterialAnalysisWorkspace workspace,
    required RawMaterialAnalysisSubmission submission,
  }) {
    if (!submission.matches(workspace)) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.submitAnalysis(
      sampleId: workspace.sample.id,
      submission: submission,
    );
  }
}

class SubmitRawMaterialQualityDecisionUseCase {
  final RawMaterialEntryRepository _repository;

  const SubmitRawMaterialQualityDecisionUseCase(this._repository);

  Future<ApiResult<bool>> call({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  }) {
    return _repository.submitQualityDecision(
      batchId: batchId,
      decision: decision,
      comments: comments,
    );
  }
}

class RecordRawMaterialActualWeightUseCase {
  final RawMaterialEntryRepository _repository;

  const RecordRawMaterialActualWeightUseCase(this._repository);

  Future<ApiResult<bool>> call({
    required int batchId,
    required double measuredQuantity,
    required String measuredImagePath,
  }) {
    return _repository.recordActualWeight(
      batchId: batchId,
      measuredQuantity: measuredQuantity,
      measuredImagePath: measuredImagePath,
    );
  }
}

class LoadRawMaterialReceivingWorkflowUseCase {
  final RawMaterialReceivingRepository _repository;

  const LoadRawMaterialReceivingWorkflowUseCase(this._repository);

  Future<ApiResult<WorkflowInfo>> call(int batchId) {
    return _repository.fetchReceivingWorkflow(batchId);
  }
}

class ReleaseRawMaterialVehicleUseCase {
  final RawMaterialReceivingRepository _repository;

  const ReleaseRawMaterialVehicleUseCase(this._repository);

  Future<ApiResult<bool>> call(int batchId) {
    return _repository.releaseVehicle(batchId);
  }
}

class RecordRawMaterialStorageUseCase {
  final RawMaterialReceivingRepository _repository;

  const RecordRawMaterialStorageUseCase(this._repository);

  Future<ApiResult<bool>> call(RawMaterialStorageDraft draft) {
    if (!draft.isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.recordStorage(draft);
  }
}

class LoadRawMaterialStorageWarehousesUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialStorageWarehousesUseCase(this._repository);

  Future<ApiResult<List<LookupOption>>> call() {
    return _repository.fetchWarehouses();
  }
}

class LoadRawMaterialStorageSilosUseCase {
  final RawMaterialReceivingRepository _repository;

  const LoadRawMaterialStorageSilosUseCase(this._repository);

  Future<ApiResult<List<LookupOption>>> call(int? warehouseId) {
    return _repository.fetchStorageSilos(warehouseId);
  }
}

class LoadRawMaterialStockUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialStockUseCase(this._repository);

  Future<ApiResult<RawMaterialStockPage>> call({required int page}) {
    return _repository.fetchRawMaterialStock(page: page);
  }
}

class LoadRawMaterialStockMovementsUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadRawMaterialStockMovementsUseCase(this._repository);

  Future<ApiResult<RawMaterialStockMovementPage>> call({
    required int inventoryRawMaterialId,
    required int page,
  }) {
    if (inventoryRawMaterialId <= 0) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.fetchRawMaterialStockMovements(
      inventoryRawMaterialId: inventoryRawMaterialId,
      page: page,
    );
  }
}

class CreateRawMaterialStockMovementUseCase {
  final RawMaterialEntryRepository _repository;

  const CreateRawMaterialStockMovementUseCase(this._repository);

  Future<ApiResult<RawMaterialStockMovement>> call(
    RawMaterialStockMovementDraft draft,
  ) {
    if (!draft.isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.createRawMaterialStockMovement(draft);
  }
}

class LoadProductStockUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadProductStockUseCase(this._repository);

  Future<ApiResult<ProductStockPage>> call({required int page}) {
    return _repository.fetchProductStock(page: page);
  }
}

class LoadProductStockMovementsUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadProductStockMovementsUseCase(this._repository);

  Future<ApiResult<ProductStockMovementPage>> call({
    required int inventoryProductId,
    required int page,
  }) {
    if (inventoryProductId <= 0) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.fetchProductStockMovements(
      inventoryProductId: inventoryProductId,
      page: page,
    );
  }
}

class CreateProductStockMovementUseCase {
  final RawMaterialEntryRepository _repository;

  const CreateProductStockMovementUseCase(this._repository);

  Future<ApiResult<ProductStockMovement>> call(
    ProductStockMovementDraft draft,
  ) {
    if (!draft.isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.createProductStockMovement(draft);
  }
}

class LoadProductStockLookupsUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadProductStockLookupsUseCase(this._repository);

  Future<ApiResult<List<LookupOption>>> products() {
    return _repository.fetchProducts();
  }

  Future<ApiResult<List<LookupOption>>> warehouses() {
    return _repository.fetchWarehouses();
  }
}

class AddProductStockUseCase {
  final RawMaterialEntryRepository _repository;

  const AddProductStockUseCase(this._repository);

  Future<ApiResult<ProductStockItem>> call(ProductStockDraft draft) {
    if (!draft.isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.addProductStock(draft);
  }
}

class LoadProductionStockReceiveCandidatesUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadProductionStockReceiveCandidatesUseCase(this._repository);

  Future<ApiResult<ProductionStockReceiveCandidatePage>> call({
    required int page,
  }) {
    return _repository.fetchProductionStockReceiveCandidates(page: page);
  }
}

class LoadProductionStockReceiveDetailUseCase {
  final RawMaterialEntryRepository _repository;

  const LoadProductionStockReceiveDetailUseCase(this._repository);

  Future<ApiResult<ProductionStockReceiveDetail>> call(
    ProductionStockReceiveCandidate candidate,
  ) {
    if (candidate.sampleId <= 0) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.fetchProductionReceiveDetail(candidate);
  }
}

class ReceiveProductionFinishedGoodsUseCase {
  final RawMaterialEntryRepository _repository;

  const ReceiveProductionFinishedGoodsUseCase(this._repository);

  Future<ApiResult<bool>> call(ProductionFinishedGoodsReceiveDraft draft) {
    if (!draft.isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _repository.receiveProductionFinishedGoods(draft);
  }
}
