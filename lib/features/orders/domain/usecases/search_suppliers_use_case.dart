import '../../../../core/errors/api_result.dart';
import '../entities/order_lookup.dart';
import '../repos/order_lookup_repository.dart';

class SearchSuppliersUseCase {
  final OrderLookupRepository _repository;

  const SearchSuppliersUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchSuppliers(search: search);
  }
}
