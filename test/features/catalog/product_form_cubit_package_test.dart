import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/errors/api_result.dart';
import 'package:flutter_pernit/core/errors/failure.dart';
import 'package:flutter_pernit/core/errors/failure_code.dart';
import 'package:flutter_pernit/features/catalog/catalog_feature.dart';

void main() {
  group('ProductFormCubit package refresh', () {
    test(
      'load replaces the stale embedded package_specs with the '
      'product-package-specs endpoint result',
      () async {
        final repo = _FakeCatalogRepository();
        // Server truth: one package exists, but the embedded product
        // payload still carries an empty/stale list.
        repo.storedPackages = const [
          ProductPackageSpec(
            id: 3,
            productId: 8,
            productName: 'Product A',
            name: 'Bag 25kg',
            packageWeightKg: '25',
            isDefault: true,
            isActive: true,
          ),
        ];
        repo.embeddedPackages = const [];

        final cubit = _cubit(repo);
        addTearDown(cubit.close);

        await cubit.load(8);

        expect(cubit.state.item?.packageSpecs, repo.storedPackages);
      },
    );

    test(
      'savePackage shows the new package even though the reloaded '
      'product payload still embeds the old list',
      () async {
        final repo = _FakeCatalogRepository();
        final cubit = _cubit(repo);
        addTearDown(cubit.close);

        await cubit.load(8);
        expect(cubit.state.item?.packageSpecs, isEmpty);

        final saved = await cubit.savePackage(
          const ProductPackageDraft(
            productId: 8,
            name: 'Bag 50kg',
            packageWeightKg: '50',
            isDefault: true,
          ),
        );

        expect(saved, isTrue);
        // The embedded list in loadProduct stays empty (stale server
        // payload); the visible list must come from the dedicated
        // endpoint / the server-returned spec.
        expect(
          cubit.state.item?.packageSpecs.map((item) => item.name),
          contains('Bag 50kg'),
        );
      },
    );

    test(
      'savePackage still reflects the server-confirmed spec when the '
      'dedicated list refresh fails',
      () async {
        final repo = _FakeCatalogRepository(packageListFails: true);
        final cubit = _cubit(repo);
        addTearDown(cubit.close);

        await cubit.load(8);

        final saved = await cubit.savePackage(
          const ProductPackageDraft(
            productId: 8,
            name: 'Bag 10kg',
            packageWeightKg: '10',
          ),
        );

        expect(saved, isTrue);
        expect(
          cubit.state.item?.packageSpecs.map((item) => item.name),
          contains('Bag 10kg'),
        );
      },
    );

    test('savePackage update replaces the spec in place', () async {
      final repo = _FakeCatalogRepository();
      repo.storedPackages = const [
        ProductPackageSpec(
          id: 4,
          productId: 8,
          productName: 'Product A',
          name: 'Bag 25kg',
          packageWeightKg: '25',
          isDefault: false,
          isActive: true,
        ),
      ];
      final cubit = _cubit(repo);
      addTearDown(cubit.close);

      await cubit.load(8);

      final saved = await cubit.savePackage(
        const ProductPackageDraft(
          productId: 8,
          name: 'Bag 30kg',
          packageWeightKg: '30',
          isDefault: true,
        ),
        id: 4,
      );

      expect(saved, isTrue);
      expect(cubit.state.item?.packageSpecs, hasLength(1));
      expect(cubit.state.item?.packageSpecs.single.name, 'Bag 30kg');
      expect(cubit.state.item?.packageSpecs.single.isDefault, isTrue);
    });
  });
}

ProductFormCubit _cubit(_FakeCatalogRepository repo) => ProductFormCubit(
  LoadProductUseCase(repo),
  SaveProductUseCase(repo),
  SaveProductPackageUseCase(repo),
  DeleteProductPackageUseCase(repo),
  SearchCatalogLookupsUseCase(repo),
  LoadProductPackagesUseCase(repo),
);

/// In-memory repo whose product payload keeps embedding a stale
/// `package_specs` list, mirroring the reported server behavior: the
/// embedded list is only refreshed much later (e.g. on formula issue),
/// while the dedicated product-package-specs store is always current.
class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository({this.packageListFails = false});

  final bool packageListFails;
  List<ProductPackageSpec> storedPackages = const [];
  List<ProductPackageSpec> embeddedPackages = const [];
  int _nextPackageId = 100;

  Product get _product => Product(
    id: 8,
    shortCode: 'P-A',
    name: 'Product A',
    categoryId: 1,
    baseUnitId: 1,
    packageSpecs: embeddedPackages,
    productionReady: false,
  );

  static const _failure = ApiFailure<List<ProductPackageSpec>>(
    Failure(code: FailureCode.network, messageKey: 'failureNetwork'),
  );

  @override
  Future<ApiResult<List<ProductPackageSpec>>> loadPackages(
    int productId,
  ) async => packageListFails
      ? _failure
      : ApiSuccess(
          storedPackages
              .where((item) => item.productId == productId)
              .toList(growable: false),
        );

  @override
  Future<ApiResult<Product>> loadProduct(int id) async => ApiSuccess(_product);

  @override
  Future<ApiResult<ProductPackageSpec>> createPackage(
    ProductPackageDraft draft,
  ) async {
    final spec = ProductPackageSpec(
      id: _nextPackageId++,
      productId: draft.productId,
      productName: _product.name,
      name: draft.name.trim(),
      packageWeightKg: draft.packageWeightKg,
      isDefault: draft.isDefault,
      isActive: draft.isActive,
    );
    storedPackages = [...storedPackages, spec];
    return ApiSuccess(spec);
  }

  @override
  Future<ApiResult<ProductPackageSpec>> updatePackage(
    int id,
    ProductPackageDraft draft,
  ) async {
    final spec = ProductPackageSpec(
      id: id,
      productId: draft.productId,
      productName: _product.name,
      name: draft.name.trim(),
      packageWeightKg: draft.packageWeightKg,
      isDefault: draft.isDefault,
      isActive: draft.isActive,
    );
    storedPackages = [
      for (final item in storedPackages) item.id == id ? spec : item,
    ];
    return ApiSuccess(spec);
  }

  @override
  Future<ApiResult<bool>> deletePackage(int id) async {
    storedPackages = storedPackages
        .where((item) => item.id != id)
        .toList(growable: false);
    return const ApiSuccess(true);
  }

  @override
  Future<ApiResult<CatalogPage<Product>>> loadProducts(ProductQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Product>> createProduct(ProductDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Product>> updateProduct(int id, ProductDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteProduct(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<CatalogPage<Formula>>> loadFormulas(FormulaQuery query) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> loadFormula(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> createFormula(FormulaDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> updateFormula(int id, FormulaDraft draft) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<bool>> deleteFormula(int id) => throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> approveFormula(int id) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> createFormulaVersion(int id) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<Formula>> setDefaultFormula(int id) =>
      throw UnimplementedError();

  @override
  Future<ApiResult<List<CatalogLookup>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  }) async => const ApiSuccess([]);
}
