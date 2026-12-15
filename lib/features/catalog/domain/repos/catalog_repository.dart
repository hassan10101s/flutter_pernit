import '../../../../core/errors/api_result.dart';
import '../entities/catalog_page.dart';
import '../entities/product.dart';
import '../entities/product_draft.dart';
import '../entities/product_package_draft.dart';
import '../entities/product_package_spec.dart';
import '../entities/formula.dart';
import '../entities/formula_draft.dart';
import '../entities/formula_query.dart';
import '../entities/product_query.dart';
import '../entities/catalog_lookup.dart';
import '../entities/catalog_lookup_type.dart';

abstract class CatalogRepository {
  Future<ApiResult<CatalogPage<Product>>> loadProducts(ProductQuery query);
  Future<ApiResult<Product>> loadProduct(int id);
  Future<ApiResult<Product>> createProduct(ProductDraft draft);
  Future<ApiResult<Product>> updateProduct(int id, ProductDraft draft);
  Future<ApiResult<bool>> deleteProduct(int id);

  Future<ApiResult<List<ProductPackageSpec>>> loadPackages(int productId);

  Future<ApiResult<ProductPackageSpec>> createPackage(
    ProductPackageDraft draft,
  );
  Future<ApiResult<ProductPackageSpec>> updatePackage(
    int id,
    ProductPackageDraft draft,
  );
  Future<ApiResult<bool>> deletePackage(int id);

  Future<ApiResult<CatalogPage<Formula>>> loadFormulas(FormulaQuery query);
  Future<ApiResult<Formula>> loadFormula(int id);
  Future<ApiResult<Formula>> createFormula(FormulaDraft draft);
  Future<ApiResult<Formula>> updateFormula(int id, FormulaDraft draft);
  Future<ApiResult<bool>> deleteFormula(int id);
  Future<ApiResult<Formula>> approveFormula(int id);
  Future<ApiResult<Formula>> createFormulaVersion(int id);
  Future<ApiResult<Formula>> setDefaultFormula(int id);

  Future<ApiResult<List<CatalogLookup>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  });
}
