import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/pagination/paginated_page.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_lookup.dart';
import 'package:flutter_pernit/features/production/domain/entities/production_silo.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_order_repository.dart';
import 'package:flutter_pernit/features/production/domain/repos/production_silo_repository.dart';
import 'package:flutter_pernit/features/production/domain/usecases/adjust_silo_stock_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_silo_movements_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_silo_stock_layers_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_silo_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/load_silos_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/production_search_warehouses_usecase.dart';
import 'package:flutter_pernit/features/production/domain/usecases/return_silo_to_warehouse_use_case.dart';
import 'package:flutter_pernit/features/production/domain/usecases/transfer_silo_use_case.dart';
import 'package:flutter_pernit/features/production/presentation/bloc/production_silo_detail_cubit.dart';

void main() {
  test(
    'searches all pages for cross-line destinations and excludes source',
    () async {
      final siloRepository = _SiloRepository();
      final cubit = _createCubit(siloRepository, _WarehouseRepository());
      await cubit.load(1);

      final silos = await cubit.searchSilos('');

      expect(silos.map((silo) => silo.id), [2, 3]);
      expect(siloRepository.requestedPages, [1, 2]);
      expect(siloRepository.requestedProductionLines, [null, null]);
      await cubit.close();
    },
  );

  test(
    'allows raw-material returns and excludes finished-goods warehouses',
    () async {
      final cubit = _createCubit(_SiloRepository(), _WarehouseRepository());

      final warehouses = await cubit.searchWarehouses('');

      expect(warehouses.map((warehouse) => warehouse.label), [
        'Raw Materials',
        'Production WIP',
        'Quarantine',
        'Rework',
      ]);
      await cubit.close();
    },
  );
}

ProductionSiloDetailCubit _createCubit(
  _SiloRepository siloRepository,
  _WarehouseRepository warehouseRepository,
) {
  return ProductionSiloDetailCubit(
    LoadSiloUseCase(siloRepository),
    LoadSiloStockLayersUseCase(siloRepository),
    LoadSiloMovementsUseCase(siloRepository),
    TransferSiloUseCase(siloRepository),
    ReturnSiloToWarehouseUseCase(siloRepository),
    AdjustSiloStockUseCase(siloRepository),
    LoadSilosUseCase(siloRepository),
    ProductionSearchWarehousesUseCase(warehouseRepository),
  );
}

ProductionSilo _silo(int id, int productionLine) => ProductionSilo(
  id: id,
  code: 'S-$id',
  name: 'Silo $id',
  productionLine: productionLine,
  productionWipWarehouse: 1,
);

class _SiloRepository implements ProductionSiloRepository {
  final requestedPages = <int>[];
  final requestedProductionLines = <int?>[];

  @override
  Future<ApiResult<ProductionSilo>> fetchSilo(int id) async =>
      ApiSuccess(_silo(id, 17));

  @override
  Future<ApiResult<List<SiloStockLayer>>> fetchStockLayers(
    int siloId, {
    int page = 1,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<List<SiloMovement>>> fetchMovements(
    int siloId, {
    int page = 1,
  }) async => const ApiSuccess([]);

  @override
  Future<ApiResult<PaginatedPage<ProductionSilo>>> fetchSilos({
    int page = 1,
    String? search,
    int? productionLine,
  }) async {
    requestedPages.add(page);
    requestedProductionLines.add(productionLine);
    return ApiSuccess(
      PaginatedPage(
        items: [_silo(page, page == 1 ? 17 : 29), if (page == 2) _silo(3, 17)],
        page: page,
        totalCount: 3,
        hasMore: page == 1,
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _WarehouseRepository implements ProductionOrderRepository {
  @override
  Future<ApiResult<List<ProductionLookup>>> searchWarehouses({
    String? search,
  }) async => const ApiSuccess([
    ProductionLookup(
      id: 1,
      label: 'Raw Materials',
      metadata: {'warehouse_type': 'raw_material'},
    ),
    ProductionLookup(
      id: 2,
      label: 'Finished Goods',
      metadata: {'warehouse_type': 'finished_goods'},
    ),
    ProductionLookup(
      id: 3,
      label: 'Production WIP',
      metadata: {'warehouse_type': 'production_wip'},
    ),
    ProductionLookup(
      id: 4,
      label: 'Quarantine',
      metadata: {'warehouse_type': 'quarantine'},
    ),
    ProductionLookup(
      id: 5,
      label: 'Rework',
      metadata: {'warehouse_type': 'rework'},
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
