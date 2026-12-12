import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/pagination/paginated_page.dart';
import '../../domain/entities/production_lookup.dart';
import '../../domain/entities/production_silo.dart';
import '../../domain/usecases/load_silos_use_case.dart';
import '../../domain/usecases/create_silo_use_case.dart';
import '../../domain/usecases/update_silo_use_case.dart';
import '../../domain/usecases/delete_silo_use_case.dart';
import '../../domain/usecases/production_search_lines_usecase.dart';
import '../../domain/usecases/production_search_wip_warehouses_usecase.dart';
import 'production_silo_state.dart';

class ProductionSiloCubit extends SafeCubit<ProductionSiloState> {
  final LoadSilosUseCase _load;
  final CreateSiloUseCase _create;
  final UpdateSiloUseCase _update;
  final DeleteSiloUseCase _delete;
  final ProductionSearchLinesUseCase _searchLines;
  final ProductionSearchWipWarehousesUseCase _searchWarehouses;
  int _requestId = 0;
  String? _search;

  ProductionSiloCubit(
    this._load,
    this._create,
    this._update,
    this._delete,
    this._searchLines,
    this._searchWarehouses,
  ) : super(const ProductionSiloInitial());

  Future<void> load({String? search}) async {
    _search = search;
    final requestId = ++_requestId;
    safeEmit(
      ProductionSiloLoading(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(page: 1, search: _search);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<PaginatedPage<ProductionSilo>>(:final data):
        safeEmit(
          ProductionSiloLoaded(
            items: data.items,
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          ProductionSiloFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore ||
        state is ProductionSiloLoading ||
        state is ProductionSiloLoadingMore) {
      return;
    }
    final requestId = ++_requestId;
    final nextPage = state.page + 1;
    safeEmit(
      ProductionSiloLoadingMore(
        items: state.items,
        page: state.page,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(page: nextPage, search: _search);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<PaginatedPage<ProductionSilo>>(:final data):
        safeEmit(
          ProductionSiloLoaded(
            items: [...state.items, ...data.items],
            page: data.page,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          ProductionSiloFailure(
            failure,
            items: state.items,
            page: state.page,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<Failure?> create(ProductionSiloDraft draft) async {
    final result = await _create(draft);
    if (isClosed) return null;
    switch (result) {
      case ApiSuccess():
        await load(search: _search);
        return null;
      case ApiFailure(:final failure):
        return failure;
    }
  }

  Future<Failure?> update(int id, ProductionSiloDraft draft) async {
    final result = await _update(id, draft);
    if (isClosed) return null;
    switch (result) {
      case ApiSuccess():
        await load();
        return null;
      case ApiFailure(:final failure):
        return failure;
    }
  }

  Future<Failure?> delete(int id) async {
    final result = await _delete(id);
    if (isClosed) return null;
    switch (result) {
      case ApiSuccess():
        await load();
        return null;
      case ApiFailure(:final failure):
        return failure;
    }
  }

  Future<List<ProductionLookup>> searchLines(String query) async {
    final result = await _searchLines(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<List<ProductionLookup>> searchWipWarehouses(String query) async {
    final result = await _searchWarehouses(search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }
}
