import '../../../../core/errors/api_result.dart';
import '../entities/order_lookup.dart';
import '../repos/order_lookup_repository.dart';

class SearchUnitsUseCase {
  final OrderLookupRepository _repository;

  const SearchUnitsUseCase(this._repository);

  Future<ApiResult<List<OrderLookup>>> call({String? search}) {
    return _repository.searchUnits(search: search);
  }
}
