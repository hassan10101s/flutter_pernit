import '../../../../core/errors/api_result.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../entities/production_silo.dart';

abstract class ProductionSiloRepository {
  Future<ApiResult<PaginatedPage<ProductionSilo>>> fetchSilos({
    int page = 1,
    String? search,
    int? productionLine,
  });

  Future<ApiResult<ProductionSilo>> fetchSilo(int id);

  Future<ApiResult<ProductionSilo>> createSilo(ProductionSiloDraft draft);

  Future<ApiResult<ProductionSilo>> updateSilo(
    int id,
    ProductionSiloDraft draft,
  );

  Future<ApiResult<void>> deleteSilo(int id);

  Future<ApiResult<List<SiloMovement>>> fetchMovements(
    int siloId, {
    int page = 1,
  });

  Future<ApiResult<List<SiloStockLayer>>> fetchStockLayers(
    int siloId, {
    int page = 1,
  });

  Future<ApiResult<ProductionSilo>> transferSilo(
    int id,
    SiloTransferDraft draft,
  );

  Future<ApiResult<SiloMovement>> returnToWarehouse(
    int id,
    SiloWarehouseReturnDraft draft,
  );

  Future<ApiResult<SiloMovement>> adjustStock(
    int id,
    SiloAdjustmentDraft draft,
  );
}
