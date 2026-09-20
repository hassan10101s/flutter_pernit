import '../../errors/api_result.dart';

class SearchUseCase<T> {
  final Future<ApiResult<List<T>>> Function({String? search}) _search;

  const SearchUseCase(this._search);

  Future<ApiResult<List<T>>> call({String? search}) {
    return _search(search: search);
  }
}
