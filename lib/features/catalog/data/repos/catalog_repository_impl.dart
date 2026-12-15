import '../../../../core/config/env_config.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../../../../core/network/connection_checker.dart';
import '../../domain/catalog_domain.dart';
import '../datasources/catalog_remote_data_source.dart';
import '../models/catalog_mappers.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remote;
  final ConnectionChecker _connectionChecker;
  final ApiErrorHandler _errorHandler;
  final EnvConfig _envConfig;

  const CatalogRepositoryImpl(
    this._remote,
    this._connectionChecker,
    this._errorHandler,
    this._envConfig,
  );

  @override
  Future<ApiResult<CatalogPage<Product>>> loadProducts(ProductQuery query) =>
      _execute(() async {
        final payload = await _remote.fetchProducts(query);
        return CatalogPage(
          items: payload.items.map(productFromJson).toList(growable: false),
          count: payload.totalCount,
          page: query.page,
          hasMore: payload.hasMore,
        );
      });

  @override
  Future<ApiResult<Product>> loadProduct(int id) =>
      _validated(id > 0,
          () async => productFromJson(await _remote.fetchProduct(id)));

  @override
  Future<ApiResult<Product>> createProduct(ProductDraft draft) =>
      _validated(
        draft.isValid,
        () async =>
            productFromJson(await _remote.createProduct(productPayload(draft))),
      );

  @override
  Future<ApiResult<Product>> updateProduct(int id, ProductDraft draft) =>
      _validated(
        id > 0 && draft.isValid,
        () async => productFromJson(
          await _remote.updateProduct(id, productPayload(draft)),
        ),
      );

  @override
  Future<ApiResult<bool>> deleteProduct(int id) =>
      _validated(id > 0, () async {
        await _remote.deleteProduct(id);
        return true;
      });

  @override
  Future<ApiResult<List<ProductPackageSpec>>> loadPackages(int productId) =>
      _validated(
        productId > 0,
        // The product-package-specs endpoint ignores the `product` query
        // filter, so keep only this product's specs client-side.
        () async => (await _remote.fetchPackages(productId))
            .map(packageFromJson)
            .where((spec) => spec.productId == productId)
            .toList(growable: false),
      );

  @override
  Future<ApiResult<ProductPackageSpec>> createPackage(
    ProductPackageDraft draft,
  ) =>
      _validated(
        draft.isValid,
        () async => packageFromJson(
          await _remote.createPackage(packagePayload(draft)),
        ),
      );

  @override
  Future<ApiResult<ProductPackageSpec>> updatePackage(
    int id,
    ProductPackageDraft draft,
  ) =>
      _validated(
        id > 0 && draft.isValid,
        () async => packageFromJson(
          await _remote.updatePackage(id, packagePayload(draft)),
        ),
      );

  @override
  Future<ApiResult<bool>> deletePackage(int id) =>
      _validated(id > 0, () async {
        await _remote.deletePackage(id);
        return true;
      });

  @override
  Future<ApiResult<CatalogPage<Formula>>> loadFormulas(FormulaQuery query) =>
      _execute(() async {
        final payload = await _remote.fetchFormulas(query);
        return CatalogPage(
          items: payload.items.map(formulaFromJson).toList(growable: false),
          count: payload.totalCount,
          page: query.page,
          hasMore: payload.hasMore,
        );
      });

  @override
  Future<ApiResult<Formula>> loadFormula(int id) =>
      _validated(id > 0,
          () async => formulaFromJson(await _remote.fetchFormula(id)));

  @override
  Future<ApiResult<Formula>> createFormula(FormulaDraft draft) =>
      _validated(
        draft.isValid,
        () async =>
            formulaFromJson(await _remote.createFormula(formulaPayload(draft))),
      );

  @override
  Future<ApiResult<Formula>> updateFormula(int id, FormulaDraft draft) =>
      _validated(
        id > 0 && draft.isValid,
        () async => formulaFromJson(
          await _remote.updateFormula(id, formulaPayload(draft)),
        ),
      );

  @override
  Future<ApiResult<bool>> deleteFormula(int id) =>
      _validated(id > 0, () async {
        await _remote.deleteFormula(id);
        return true;
      });

  @override
  Future<ApiResult<Formula>> approveFormula(int id) =>
      _formulaAction(id, 'approve');

  @override
  Future<ApiResult<Formula>> createFormulaVersion(int id) =>
      _formulaAction(id, 'new-version');

  @override
  Future<ApiResult<Formula>> setDefaultFormula(int id) =>
      _formulaAction(id, 'set-default');

  Future<ApiResult<Formula>> _formulaAction(int id, String action) =>
      _validated(
        id > 0,
        () async => formulaFromJson(await _remote.formulaAction(id, action)),
      );

  @override
  Future<ApiResult<List<CatalogLookup>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  }) =>
      _execute(() async {
        final payload = await _remote.searchLookups(type, search: search);
        return payload
            .map((json) => lookupFromJson(json, type))
            .where((item) => item.id > 0 && item.label.isNotEmpty)
            .toList(growable: false);
      });

  Future<ApiResult<T>> _validated<T>(
    bool isValid,
    Future<T> Function() request,
  ) {
    if (!isValid) {
      return Future.value(
        const ApiFailure(
          Failure(
            code: FailureCode.validation,
            messageKey: 'failureValidation',
          ),
        ),
      );
    }
    return _execute(request);
  }

  Future<ApiResult<T>> _execute<T>(Future<T> Function() request) async {
    if (!_envConfig.hasApiBaseUrl) {
      return const ApiFailure(
        Failure(
          code: FailureCode.unknown,
          messageKey: 'failureConfigurationMissing',
        ),
      );
    }
    if (!await _connectionChecker.hasConnection) {
      return const ApiFailure(
        Failure(
          code: FailureCode.internetRequired,
          messageKey: 'failureNetwork',
        ),
      );
    }
    try {
      return ApiSuccess(await request());
    } on Object catch (error) {
      return ApiFailure(_errorHandler.handle(error));
    }
  }
}
