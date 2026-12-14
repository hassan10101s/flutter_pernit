import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/production_lookup.dart';
import '../../domain/entities/production_silo.dart';
import '../../domain/usecases/adjust_silo_stock_use_case.dart';
import '../../domain/usecases/load_silo_movements_use_case.dart';
import '../../domain/usecases/load_silos_use_case.dart';
import '../../domain/usecases/load_silo_stock_layers_use_case.dart';
import '../../domain/usecases/load_silo_use_case.dart';
import '../../domain/usecases/production_search_warehouses_usecase.dart';
import '../../domain/usecases/return_silo_to_warehouse_use_case.dart';
import '../../domain/usecases/transfer_silo_use_case.dart';
import 'production_silo_detail_state.dart';

class ProductionSiloDetailCubit extends SafeCubit<ProductionSiloDetailState> {
  final LoadSiloUseCase _loadSilo;
  final LoadSiloStockLayersUseCase _loadLayers;
  final LoadSiloMovementsUseCase _loadMovements;
  final TransferSiloUseCase _transfer;
  final ReturnSiloToWarehouseUseCase _returnToWarehouse;
  final AdjustSiloStockUseCase _adjustStock;
  final LoadSilosUseCase _searchSilos;
  final ProductionSearchWarehousesUseCase _searchWarehouses;

  ProductionSiloDetailCubit(
    this._loadSilo,
    this._loadLayers,
    this._loadMovements,
    this._transfer,
    this._returnToWarehouse,
    this._adjustStock,
    this._searchSilos,
    this._searchWarehouses,
  ) : super(const ProductionSiloDetailInitial());

  Future<void> load(int siloId) async {
    safeEmit(const ProductionSiloDetailLoading());
    final siloResult = await _loadSilo(siloId);
    if (isClosed) return;
    switch (siloResult) {
      case ApiSuccess<ProductionSilo>(:final data):
        final layersResult = await _loadLayers(data.id, page: 1);
        if (isClosed) return;
        final movementsResult = await _loadMovements(data.id, page: 1);
        if (isClosed) return;
        final layers = switch (layersResult) {
          ApiSuccess<List<SiloStockLayer>>(data: final l) => l,
          _ => <SiloStockLayer>[],
        };
        final movements = switch (movementsResult) {
          ApiSuccess<List<SiloMovement>>(data: final m) => m,
          _ => <SiloMovement>[],
        };
        final historyFailure = switch (movementsResult) {
          ApiFailure(:final failure) => failure,
          _ => null,
        };
        final layerFailure = switch (layersResult) {
          ApiFailure(:final failure) => failure,
          _ => null,
        };
        safeEmit(
          ProductionSiloDetailLoaded(
            silo: data,
            layers: layers,
            movements: movements,
            failure: layerFailure ?? historyFailure,
            historyFailure: historyFailure,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(ProductionSiloDetailFailure(failure));
    }
  }

  Future<Failure?> transfer(int siloId, SiloTransferDraft draft) async {
    if (state is! ProductionSiloDetailLoaded) return null;
    safeEmit((state as ProductionSiloDetailLoaded).copyWith(submitting: true));
    final result = await _transfer(siloId, draft);
    if (isClosed) return null;
    if (state is! ProductionSiloDetailLoaded) return null;
    switch (result) {
      case ApiSuccess():
        await load(siloId);
        return null;
      case ApiFailure(:final failure):
        safeEmit(
          (state as ProductionSiloDetailLoaded).copyWith(
            submitting: false,
            failure: failure,
          ),
        );
        return failure;
    }
  }

  Future<Failure?> adjustStock(int siloId, SiloAdjustmentDraft draft) async {
    if (state is! ProductionSiloDetailLoaded) return null;
    safeEmit((state as ProductionSiloDetailLoaded).copyWith(submitting: true));
    final result = await _adjustStock(siloId, draft);
    if (isClosed) return null;
    if (state is! ProductionSiloDetailLoaded) return null;
    switch (result) {
      case ApiSuccess():
        await load(siloId);
        return null;
      case ApiFailure(:final failure):
        safeEmit(
          (state as ProductionSiloDetailLoaded).copyWith(
            submitting: false,
            failure: failure,
          ),
        );
        return failure;
    }
  }

  Future<Failure?> returnToWarehouse(
    int siloId,
    SiloWarehouseReturnDraft draft,
  ) async {
    if (state is! ProductionSiloDetailLoaded) return null;
    safeEmit((state as ProductionSiloDetailLoaded).copyWith(submitting: true));
    final result = await _returnToWarehouse(siloId, draft);
    if (isClosed) return null;
    if (state is! ProductionSiloDetailLoaded) return null;
    switch (result) {
      case ApiSuccess():
        await load(siloId);
        return null;
      case ApiFailure(:final failure):
        safeEmit(
          (state as ProductionSiloDetailLoaded).copyWith(
            submitting: false,
            failure: failure,
          ),
        );
        return failure;
    }
  }

  Future<List<ProductionLookup>> searchSilos(String query) async {
    final current = state;
    final source = current is ProductionSiloDetailLoaded ? current.silo : null;
    final silos = <ProductionLookup>[];
    var page = 1;
    while (true) {
      final result = await _searchSilos(
        page: page,
        search: query,
        productionLine: source?.productionLine,
      );
      switch (result) {
        case ApiSuccess(:final data):
          silos.addAll(
            data.items
                .where(
                  (s) =>
                      source == null ||
                      (s.id != source.id &&
                          s.productionLine == source.productionLine &&
                          (s.currentRawMaterial == null ||
                              s.currentRawMaterial ==
                                  source.currentRawMaterial) &&
                          (s.maxCapacityKg == null ||
                              (s.totalQuantityKg ?? 0) < s.maxCapacityKg!)),
                )
                .map(
                  (s) => ProductionLookup(
                    id: s.id,
                    label: '${s.code} — ${s.name}',
                  ),
                ),
          );
          if (!data.hasMore) {
            return silos;
          }
          page += 1;
        case ApiFailure():
          return const [];
      }
    }
  }

  Future<List<ProductionLookup>> searchWarehouses(String query) async {
    final result = await _searchWarehouses(search: query);
    return switch (result) {
      ApiSuccess(:final data) =>
        data
            .where(
              (warehouse) => const {
                'raw_material',
                'production_wip',
                'quarantine',
                'rework',
              }.contains(warehouse.metadata['warehouse_type']),
            )
            .toList(growable: false),
      ApiFailure() => const [],
    };
  }
}
