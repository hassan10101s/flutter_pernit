import '../../../../core/pagination/page_payload.dart';
import '../../domain/catalog_domain.dart';

abstract class CatalogRemoteDataSource {
  Future<PagePayload> fetchProducts(ProductQuery query);
  Future<Map<String, dynamic>> fetchProduct(int id);
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateProduct(
    int id,
    Map<String, dynamic> data,
  );
  Future<void> deleteProduct(int id);

  Future<List<Map<String, dynamic>>> fetchPackages(int productId);

  Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updatePackage(
    int id,
    Map<String, dynamic> data,
  );
  Future<void> deletePackage(int id);

  Future<PagePayload> fetchFormulas(FormulaQuery query);
  Future<Map<String, dynamic>> fetchFormula(int id);
  Future<Map<String, dynamic>> createFormula(Map<String, dynamic> data);
  Future<Map<String, dynamic>> updateFormula(
    int id,
    Map<String, dynamic> data,
  );
  Future<void> deleteFormula(int id);
  Future<Map<String, dynamic>> formulaAction(int id, String action);

  Future<List<Map<String, dynamic>>> searchLookups(
    CatalogLookupType type, {
    String? search,
  });
}
