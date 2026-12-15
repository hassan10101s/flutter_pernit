import 'package:equatable/equatable.dart';

import '../../../../core/bloc/safe_cubit.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/catalog_domain.dart';

sealed class CatalogListState<T> extends Equatable {
  final List<T> items;
  final int count;
  final bool hasMore;
  final Failure? failure;

  const CatalogListState({
    this.items = const [],
    this.count = 0,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, count, hasMore, failure];
}

final class CatalogListInitial<T> extends CatalogListState<T> {
  const CatalogListInitial();
}

final class CatalogListLoading<T> extends CatalogListState<T> {
  const CatalogListLoading({super.items, super.count, super.hasMore});
}

final class CatalogListLoaded<T> extends CatalogListState<T> {
  const CatalogListLoaded({
    required super.items,
    required super.count,
    required super.hasMore,
  });
}

final class CatalogListFailure<T> extends CatalogListState<T> {
  const CatalogListFailure(
    Failure failure, {
    super.items,
    super.count,
    super.hasMore,
  }) : super(failure: failure);
}

class ProductListCubit extends SafeCubit<CatalogListState<Product>> {
  final LoadProductsUseCase _load;
  final DeleteProductUseCase _delete;
  ProductQuery _query = const ProductQuery();
  int _requestId = 0;

  ProductListCubit(this._load, this._delete)
    : super(const CatalogListInitial());

  ProductQuery get query => _query;

  Future<void> load({String? search}) async {
    _query = ProductQuery(page: 1, search: search ?? _query.search);
    final requestId = ++_requestId;
    safeEmit(
      CatalogListLoading(
        items: state.items,
        count: state.count,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(_query);
    if (requestId != _requestId) return;
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          CatalogListLoaded(
            items: data.items,
            count: data.count,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          CatalogListFailure(
            failure,
            items: state.items,
            count: state.count,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is CatalogListLoading<Product>) return;
    final next = ProductQuery(
      page: _query.page + 1,
      search: _query.search,
      ordering: _query.ordering,
    );
    safeEmit(
      CatalogListLoading(
        items: state.items,
        count: state.count,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(next);
    switch (result) {
      case ApiSuccess(:final data):
        _query = next;
        safeEmit(
          CatalogListLoaded(
            items: [...state.items, ...data.items],
            count: data.count,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          CatalogListFailure(
            failure,
            items: state.items,
            count: state.count,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<bool> delete(int id) async {
    final result = await _delete(id);
    switch (result) {
      case ApiSuccess():
        await load();
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          CatalogListFailure(
            failure,
            items: state.items,
            count: state.count,
            hasMore: state.hasMore,
          ),
        );
        return false;
    }
  }
}

class FormulaListCubit extends SafeCubit<CatalogListState<Formula>> {
  final LoadFormulasUseCase _load;
  FormulaQuery _query = const FormulaQuery();
  int _requestId = 0;

  FormulaListCubit(this._load) : super(const CatalogListInitial());

  FormulaQuery get query => _query;

  Future<void> load({String? search, String? status}) async {
    _query = FormulaQuery(
      page: 1,
      search: search ?? _query.search,
      productId: _query.productId,
      status: status,
      isDefault: _query.isDefault,
      ordering: _query.ordering,
    );
    final requestId = ++_requestId;
    safeEmit(
      CatalogListLoading(
        items: state.items,
        count: state.count,
        hasMore: state.hasMore,
      ),
    );
    final result = await _load(_query);
    if (requestId != _requestId) return;
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          CatalogListLoaded(
            items: data.items,
            count: data.count,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          CatalogListFailure(
            failure,
            items: state.items,
            count: state.count,
            hasMore: state.hasMore,
          ),
        );
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state is CatalogListLoading<Formula>) return;
    final next = FormulaQuery(
      page: _query.page + 1,
      search: _query.search,
      productId: _query.productId,
      status: _query.status,
      isDefault: _query.isDefault,
      ordering: _query.ordering,
    );
    final result = await _load(next);
    switch (result) {
      case ApiSuccess(:final data):
        _query = next;
        safeEmit(
          CatalogListLoaded(
            items: [...state.items, ...data.items],
            count: data.count,
            hasMore: data.hasMore,
          ),
        );
      case ApiFailure(:final failure):
        safeEmit(
          CatalogListFailure(
            failure,
            items: state.items,
            count: state.count,
            hasMore: state.hasMore,
          ),
        );
    }
  }
}

sealed class CatalogFormState<T> extends Equatable {
  final T? item;
  final Failure? failure;
  final bool isLoading;
  final bool isSubmitting;
  final bool succeeded;

  const CatalogFormState({
    this.item,
    this.failure,
    this.isLoading = false,
    this.isSubmitting = false,
    this.succeeded = false,
  });

  @override
  List<Object?> get props => [
    item,
    failure,
    isLoading,
    isSubmitting,
    succeeded,
  ];
}

final class CatalogFormReady<T> extends CatalogFormState<T> {
  const CatalogFormReady({super.item, super.succeeded});
}

final class CatalogFormLoading<T> extends CatalogFormState<T> {
  const CatalogFormLoading({super.item}) : super(isLoading: true);
}

final class CatalogFormSubmitting<T> extends CatalogFormState<T> {
  const CatalogFormSubmitting({super.item}) : super(isSubmitting: true);
}

final class CatalogFormFailure<T> extends CatalogFormState<T> {
  const CatalogFormFailure(Failure failure, {super.item})
    : super(failure: failure);
}

class ProductFormCubit extends SafeCubit<CatalogFormState<Product>> {
  final LoadProductUseCase _load;
  final SaveProductUseCase _save;
  final SaveProductPackageUseCase _savePackage;
  final DeleteProductPackageUseCase _deletePackage;
  final SearchCatalogLookupsUseCase _lookups;
  final LoadProductPackagesUseCase _loadPackages;

  ProductFormCubit(
    this._load,
    this._save,
    this._savePackage,
    this._deletePackage,
    this._lookups,
    this._loadPackages,
  ) : super(const CatalogFormReady());

  Future<void> load(int id) async {
    safeEmit(CatalogFormLoading(item: state.item));
    final result = await _load(id);
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(CatalogFormReady(item: await _withFreshPackages(data)));
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: state.item));
    }
  }

  /// The product payload embeds `package_specs`, but the server does not
  /// refresh that embedded list right after a package write (it only
  /// catches up later), so reopening a product showed stale/no packages.
  /// The dedicated product-package-specs endpoint is the source of truth;
  /// fall back to the embedded list when it cannot be read (e.g. the user
  /// lacks the view permission).
  Future<Product> _withFreshPackages(Product product) async {
    final result = await _loadPackages(product.id);
    return switch (result) {
      ApiSuccess(:final data) => product.copyWith(packageSpecs: data),
      ApiFailure() => product,
    };
  }

  Future<bool> save(ProductDraft draft, {int? id}) async {
    safeEmit(CatalogFormSubmitting(item: state.item));
    final result = await _save(draft, id: id);
    return _emitResult(result, succeeded: true);
  }

  Future<bool> savePackage(ProductPackageDraft draft, {int? id}) async {
    safeEmit(CatalogFormSubmitting(item: state.item));
    final result = await _savePackage(draft, id: id);
    switch (result) {
      case ApiSuccess(:final data):
        // The server confirmed the write. Refresh the specs from their
        // dedicated endpoint instead of reloading the product: reloading
        // relied on the embedded `package_specs`, which the server does
        // not update immediately, so the new package never appeared.
        // Keep the server-returned spec as the fallback if the refresh
        // read fails, so the list always reflects the confirmed write.
        await _refreshPackages(draft.productId, saved: data);
        return true;
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: state.item));
        return false;
    }
  }

  Future<bool> deletePackage(int id) async {
    final product = state.item;
    if (product == null) return false;
    safeEmit(CatalogFormSubmitting(item: product));
    final result = await _deletePackage(id);
    switch (result) {
      case ApiSuccess():
        await _refreshPackages(product.id, removedId: id);
        return true;
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: product));
        return false;
    }
  }

  Future<void> _refreshPackages(
    int productId, {
    ProductPackageSpec? saved,
    int? removedId,
  }) async {
    final current = state.item;
    if (current == null || current.id != productId) {
      await load(productId);
      return;
    }
    final result = await _loadPackages(productId);
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(
          CatalogFormReady(
            item: current.copyWith(
              packageSpecs: saved == null
                  ? data
                  : _upsertPackage(data, saved),
            ),
          ),
        );
      case ApiFailure():
        // Server confirmed the write; reflect it from the returned spec
        // (or the removed id) instead of leaving the stale list on screen.
        final fallback = removedId == null
            ? _upsertPackage(current.packageSpecs, saved!)
            : current.packageSpecs
                  .where((item) => item.id != removedId)
                  .toList(growable: false);
        safeEmit(CatalogFormReady(item: current.copyWith(packageSpecs: fallback)));
    }
  }

  static List<ProductPackageSpec> _upsertPackage(
    List<ProductPackageSpec> items,
    ProductPackageSpec spec,
  ) {
    final updated = items
        .map((item) => item.id == spec.id ? spec : item)
        .toList(growable: false);
    if (updated.any((item) => item.id == spec.id)) return updated;
    return [...updated, spec];
  }

  Future<List<CatalogLookup>> search(
    CatalogLookupType type,
    String query,
  ) async {
    final result = await _lookups(type, search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  bool _emitResult(ApiResult<Product> result, {bool succeeded = false}) {
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(CatalogFormReady(item: data, succeeded: succeeded));
        return true;
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: state.item));
        return false;
    }
  }
}

class FormulaFormCubit extends SafeCubit<CatalogFormState<Formula>> {
  final LoadFormulaUseCase _load;
  final SaveFormulaUseCase _save;
  final DeleteFormulaUseCase _delete;
  final FormulaActionUseCase _actions;
  final SearchCatalogLookupsUseCase _lookups;

  FormulaFormCubit(
    this._load,
    this._save,
    this._delete,
    this._actions,
    this._lookups,
  ) : super(const CatalogFormReady());

  Future<void> load(int id) async {
    safeEmit(CatalogFormLoading(item: state.item));
    _emit(await _load(id));
  }

  Future<bool> save(FormulaDraft draft, {int? id}) async {
    safeEmit(CatalogFormSubmitting(item: state.item));
    return _emit(await _save(draft, id: id), succeeded: true);
  }

  Future<bool> delete(int id) async {
    safeEmit(CatalogFormSubmitting(item: state.item));
    final result = await _delete(id);
    switch (result) {
      case ApiSuccess():
        safeEmit(const CatalogFormReady(succeeded: true));
        return true;
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: state.item));
        return false;
    }
  }

  Future<bool> approve(int id) => _action(_actions.approve(id));
  Future<bool> newVersion(int id) => _action(_actions.newVersion(id));
  Future<bool> setDefault(int id) => _action(_actions.setDefault(id));

  Future<bool> _action(Future<ApiResult<Formula>> request) async {
    safeEmit(CatalogFormSubmitting(item: state.item));
    return _emit(await request, succeeded: true);
  }

  Future<List<CatalogLookup>> search(
    CatalogLookupType type,
    String query,
  ) async {
    final result = await _lookups(type, search: query);
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  bool _emit(ApiResult<Formula> result, {bool succeeded = false}) {
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(CatalogFormReady(item: data, succeeded: succeeded));
        return true;
      case ApiFailure(:final failure):
        safeEmit(CatalogFormFailure(failure, item: state.item));
        return false;
    }
  }
}
