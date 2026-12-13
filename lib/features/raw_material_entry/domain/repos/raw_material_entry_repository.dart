import '../../../../core/errors/api_result.dart';
import '../../../../core/domain/entities/workflow_info.dart';
import '../entities/raw_material_entry.dart';
import '../entities/raw_material_entry_lookup.dart';
import '../entities/inventory_workflow.dart';
import '../entities/raw_material_workflow.dart';

abstract class RawMaterialEntryRepository {
  Future<ApiResult<List<RawMaterialEntry>>> fetchEntries({
    RawMaterialEntryStatus? status,
  });

  Future<ApiResult<List<LookupOption>>> fetchRawMaterials({String? search});

  Future<ApiResult<List<LookupOption>>> fetchProducts({String? search});

  Future<ApiResult<List<LookupOption>>> fetchWarehouses({String? search});

  Future<ApiResult<List<LookupOption>>> fetchPurchaseOrderDetails({
    String? search,
  });

  Future<ApiResult<List<LookupOption>>> fetchDrivers({String? search});

  Future<ApiResult<RawMaterialEntryLookups>> fetchLookups();

  Future<ApiResult<RawMaterialEntry>> createEntry(RawMaterialEntryDraft draft);

  Future<ApiResult<RawMaterialEntryPage>> fetchWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    required int page,
  });

  Future<ApiResult<RawMaterialSample>> takeSample(int batchId);

  Future<ApiResult<RawMaterialSamplePage>> fetchSamples({
    int? batchId,
    required int page,
  });

  Future<ApiResult<RawMaterialAnalysisWorkspace>> fetchAnalysisWorkspace(
    int sampleId,
  );

  Future<ApiResult<RawMaterialAnalysisWorkspace>> submitAnalysis({
    required int sampleId,
    required RawMaterialAnalysisSubmission submission,
  });

  Future<ApiResult<bool>> submitQualityDecision({
    required int batchId,
    required RawMaterialQualityDecision decision,
    String? comments,
  });

  Future<ApiResult<bool>> recordActualWeight({
    required int batchId,
    required double measuredQuantity,
    required String measuredImagePath,
  });

  Future<ApiResult<RawMaterialStockPage>> fetchRawMaterialStock({
    required int page,
  });

  Future<ApiResult<RawMaterialStockMovementPage>>
  fetchRawMaterialStockMovements({
    required int inventoryRawMaterialId,
    required int page,
  });

  Future<ApiResult<RawMaterialStockMovement>> createRawMaterialStockMovement(
    RawMaterialStockMovementDraft draft,
  );

  Future<ApiResult<ProductStockPage>> fetchProductStock({required int page});

  Future<ApiResult<ProductStockMovementPage>> fetchProductStockMovements({
    required int inventoryProductId,
    required int page,
  });

  Future<ApiResult<ProductStockMovement>> createProductStockMovement(
    ProductStockMovementDraft draft,
  );

  Future<ApiResult<ProductStockItem>> addProductStock(ProductStockDraft draft);

  Future<ApiResult<ProductionStockReceiveCandidatePage>>
  fetchProductionStockReceiveCandidates({required int page});

  Future<ApiResult<ProductionStockReceiveDetail>> fetchProductionReceiveDetail(
    ProductionStockReceiveCandidate candidate,
  );

  Future<ApiResult<bool>> receiveProductionFinishedGoods(
    ProductionFinishedGoodsReceiveDraft draft,
  );
}

abstract interface class FilteredRawMaterialEntryRepository {
  Future<ApiResult<List<RawMaterialEntry>>> fetchFilteredEntries({
    RawMaterialEntryStatus? status,
    bool pending = false,
    DateTime? createdAfter,
    DateTime? createdBefore,
  });

  Future<ApiResult<RawMaterialEntryPage>> fetchFilteredWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  });
}

abstract interface class RawMaterialReceivingRepository {
  Future<ApiResult<WorkflowInfo>> fetchReceivingWorkflow(int batchId);

  Future<ApiResult<List<LookupOption>>> fetchStorageSilos(int? warehouseId);

  Future<ApiResult<bool>> releaseVehicle(int batchId);

  Future<ApiResult<bool>> recordStorage(RawMaterialStorageDraft draft);
}

extension RawMaterialEntryRepositoryFiltering on RawMaterialEntryRepository {
  Future<ApiResult<List<RawMaterialEntry>>> fetchFilteredEntries({
    RawMaterialEntryStatus? status,
    bool pending = false,
    DateTime? createdAfter,
    DateTime? createdBefore,
  }) {
    if (this is FilteredRawMaterialEntryRepository) {
      return (this as FilteredRawMaterialEntryRepository).fetchFilteredEntries(
        status: status,
        pending: pending,
        createdAfter: createdAfter,
        createdBefore: createdBefore,
      );
    }
    return fetchEntries(status: status);
  }

  Future<ApiResult<RawMaterialEntryPage>> fetchFilteredWorkflowEntries({
    RawMaterialEntryStatus? status,
    bool? isInStock,
    DateTime? createdAfter,
    DateTime? createdBefore,
    required int page,
  }) {
    if (this is FilteredRawMaterialEntryRepository) {
      return (this as FilteredRawMaterialEntryRepository)
          .fetchFilteredWorkflowEntries(
            status: status,
            isInStock: isInStock,
            createdAfter: createdAfter,
            createdBefore: createdBefore,
            page: page,
          );
    }
    return fetchWorkflowEntries(
      status: status,
      isInStock: isInStock,
      page: page,
    );
  }
}
