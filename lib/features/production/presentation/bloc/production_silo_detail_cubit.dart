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
import '../../domain/usecases/production_search_wip_warehouses_usecase.dart';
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
  final ProductionSearchWipWarehousesUseCase _searchWarehouses;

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
        final layersHasMore = layers.length >= 20;
        final movementsHasMore = movements.length >= 20;
        safeEmit(ProductionSiloDetailLoaded(
          silo: data,
          layers: layers,
          movements: movements,
          layersPage: 1,
          movementsPage: 1,
          layersHasMore: layersHasMore,
          movementsHasMore: movementsHasMore,
        ));
      case ApiFailure(:final failure):
        safeEmit(ProductionSiloDetailFailure(failure));
    }
  }

  Future<void> loadMoreLayers(int siloId) async {
    final current = state;
    if (current is! ProductionSiloDetailLoaded) return;
    if (!current.layersHasMore || current.layersLoading) return;
    final nextPage = current.layersPage + 1;
    safeEmit(current.copyWith(layersLoading: true));
    final result = await _loadLayers(siloId, page: nextPage);
    if (isClosed) return;
    if (state is! ProductionSiloDetailLoaded) return;
    final updated = state as ProductionSiloDetailLoaded;
    switch (result) {
      case ApiSuccess<List<SiloStockLayer>>(:final data):
        safeEmit(updated.copyWith(
          layers: [...updated.layers, ...data],
          layersPage: nextPage,
          layersHasMore: data.length >= 20,
          layersLoading: false,
        ));
      case ApiFailure(:final failure):
        safeEmit(updated.copyWith(layersLoading: false, failure: failure));
    }
  }

  Future<void> loadMoreMovements(int siloId) async {
    final current = state;
    if (current is! ProductionSiloDetailLoaded) return;
    if (!current.movementsHasMore || current.movementsLoading) return;
    final nextPage = current.movementsPage + 1;
    safeEmit(current.copyWith(movementsLoading: true));
    final result = await _loadMovements(siloId, page: nextPage);
    if (isClosed) return;
    if (state is! ProductionSiloDetailLoaded) return;
    final updated = state as ProductionSiloDetailLoaded;
    switch (result) {
      case ApiSuccess<List<SiloMovement>>(:final data):
        safeEmit(updated.copyWith(
          movements: [...updated.movements, ...data],
          movementsPage: nextPage,
          movementsHasMore: data.length >= 20,
          movementsLoading: false,
        ));
      case ApiFailure(:final failure):
        safeEmit(updated.copyWith(movementsLoading: false, failure: failure));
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

  Future<Failure?> returnToWarehouse(int siloId, SiloWarehouseReturnDraft draft) async {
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
    final result = await _searchSilos(page: 1, search: query);
    return switch (result) {
      ApiSuccess<List<ProductionSilo>>(:final data) => data
          .map((s) => ProductionLookup(id: s.id, label: '${s.code} — ${s.name}'))
          .toList(growable: false),
      ApiFailure() => const [],
    };
  }

  Future<List<ProductionLookup>> searchWarehouses(String query) async {
    final result = await _searchWarehouses(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
