import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../../../../core/errors/api_result.dart';
import '../../domain/entities/production_silo.dart';
import '../../domain/repos/production_silo_repository.dart';
import '../datasources/production_silo_remote_data_source.dart';
import '../models/production_silo_model.dart';

class ProductionSiloRepositoryImpl implements ProductionSiloRepository {
  final ProductionSiloRemoteDataSource _dataSource;
  final ApiErrorHandler _errorHandler;

  ProductionSiloRepositoryImpl(this._dataSource, this._errorHandler);

  @override
  Future<ApiResult<PaginatedPage<ProductionSilo>>> fetchSilos({
    int page = 1,
    String? search,
    int? productionLine,
  }) async {
    try {
      final result = await _dataSource.fetchSilos(
        page: page,
        search: search,
        productionLine: productionLine,
      );
      final silos = result.items
          .map(ProductionSiloModel.fromJson)
          .toList(growable: false);
      return ApiSuccess(
        PaginatedPage(
          items: silos,
          page: page,
          totalCount: result.totalCount,
          hasMore: result.hasMore,
        ),
      );
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionSilo>> fetchSilo(int id) async {
    try {
      final result = await _dataSource.fetchSilo(id);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionSilo>> createSilo(
    ProductionSiloDraft draft,
  ) async {
    try {
      final model = ProductionSiloModel.fromDraft(draft);
      final result = await _dataSource.createSilo(model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionSilo>> updateSilo(
    int id,
    ProductionSiloDraft draft,
  ) async {
    try {
      final model = ProductionSiloModel.fromDraft(draft);
      final result = await _dataSource.updateSilo(id, model);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> deleteSilo(int id) async {
    try {
      await _dataSource.deleteSilo(id);
      return const ApiSuccess(null);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<List<SiloMovement>>> fetchMovements(
    int siloId, {
    int page = 1,
  }) async {
    try {
      final result = await _dataSource.fetchMovements(siloId, page: page);
      final movements = result.items
          .map(SiloMovementModel.fromJson)
          .toList(growable: false);
      return ApiSuccess(movements);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<List<SiloStockLayer>>> fetchStockLayers(
    int siloId, {
    int page = 1,
  }) async {
    try {
      final result = await _dataSource.fetchStockLayers(siloId, page: page);
      final layers = result.items
          .map(SiloStockLayerModel.fromJson)
          .toList(growable: false);
      return ApiSuccess(layers);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<ProductionSilo>> transferSilo(
    int id,
    SiloTransferDraft draft,
  ) async {
    try {
      final data = <String, dynamic>{
        'destination_silo': draft.destinationSilo,
        'quantity': draft.quantity.toString(),
        'unit': draft.unit.name,
        'reason': draft.reason,
      };
      final result = await _dataSource.transferSilo(id, data);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SiloMovement>> returnToWarehouse(
    int id,
    SiloWarehouseReturnDraft draft,
  ) async {
    try {
      final data = <String, dynamic>{
        'warehouse': draft.warehouse,
        if (draft.storageSilo != null) 'storage_silo': draft.storageSilo,
        'quantity': draft.quantity.toString(),
        'unit': draft.unit.name,
        if (draft.reason != null) 'reason': draft.reason,
      };
      final result = await _dataSource.returnToWarehouse(
        id,
        data,
        draft.weightImagePath,
      );
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<SiloMovement>> adjustStock(
    int id,
    SiloAdjustmentDraft draft,
  ) async {
    try {
      final data = <String, dynamic>{
        'type': draft.type.name,
        'quantity': draft.quantity.toString(),
        'unit': draft.unit.name,
        'reason': draft.reason,
      };
      final result = await _dataSource.adjustStock(id, data);
      return ApiSuccess(result);
    } catch (e) {
      return ApiFailure(_errorHandler.handle(e));
    }
  }
}
