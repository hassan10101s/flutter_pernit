import '../../../../core/errors/api_result.dart';
import '../repos/auth_repository.dart';

class LogoutUseCase {
  final AuthRepository _repository;

  const LogoutUseCase(this._repository);

  Future<ApiResult<void>> call() {
    return _repository.logout();
  }
}
