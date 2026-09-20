import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/production_line.dart';
import '../../domain/usecases/load_lines_use_case.dart';
import '../../domain/usecases/create_line_use_case.dart';
import '../../domain/usecases/update_line_use_case.dart';
import '../../domain/usecases/delete_line_use_case.dart';
import 'production_line_state.dart';

class ProductionLineCubit extends SafeCubit<ProductionLineState> {
  final LoadLinesUseCase _load;
  final CreateLineUseCase _create;
  final UpdateLineUseCase _update;
  final DeleteLineUseCase _delete;
  int _requestId = 0;

  ProductionLineCubit(
    this._load,
    this._create,
    this._update,
    this._delete,
  ) : super(const ProductionLineInitial());

  Future<void> load({String? search}) async {
    final requestId = ++_requestId;
    safeEmit(ProductionLineLoading(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: 1, search: search);
    if (requestId != _requestId || isClosed) return;
    switch (result) {
      case ApiSuccess<List<ProductionLine>>(:final data):
        safeEmit(ProductionLineLoaded(items: data, page: 1, hasMore: data.length >= 20));
      case ApiFailure<List<ProductionLine>>(:final failure):
        safeEmit(ProductionLineFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is ProductionLineLoadingMore) return;
    final nextPage = state.page + 1;
    safeEmit(ProductionLineLoadingMore(items: state.items, page: state.page, hasMore: state.hasMore));
    final result = await _load(page: nextPage);
    if (isClosed) return;
    switch (result) {
      case ApiSuccess<List<ProductionLine>>(:final data):
        safeEmit(ProductionLineLoaded(
          items: [...state.items, ...data],
          page: nextPage,
          hasMore: data.length >= 20,
        ));
      case ApiFailure<List<ProductionLine>>(:final failure):
        safeEmit(ProductionLineFailure(failure, items: state.items, page: state.page, hasMore: state.hasMore));
    }
  }

  Future<Failure?> create(ProductionLineDraft draft) async {
    final result = await _create(draft);
    if (isClosed) return null;
    switch (result) {
      case ApiSuccess():
        await load();
        return null;
      case ApiFailure(:final failure):
        return failure;
    }
  }

  Future<Failure?> update(int id, ProductionLineDraft draft) async {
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
}
