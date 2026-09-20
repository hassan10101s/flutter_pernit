import '../../../../core/errors/api_result.dart';
import '../entities/catalog_lookup.dart';
import '../entities/catalog_lookup_type.dart';
import '../repos/catalog_repository.dart';

class SearchCatalogLookupsUseCase {
  final CatalogRepository _repository;
  const SearchCatalogLookupsUseCase(this._repository);
  Future<ApiResult<List<CatalogLookup>>> call(
    CatalogLookupType type, {
    String? search,
  }) => _repository.searchLookups(type, search: search);
}
