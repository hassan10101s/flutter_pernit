import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/product_package_draft.dart';
import '../entities/product_package_spec.dart';
import '../repos/catalog_repository.dart';

class SaveProductPackageUseCase {
  final CatalogRepository _repository;
  const SaveProductPackageUseCase(this._repository);
  Future<ApiResult<ProductPackageSpec>> call(
    ProductPackageDraft draft, {
    int? id,
  }) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<ProductPackageSpec>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return id == null
        ? _repository.createPackage(draft)
        : _repository.updatePackage(id, draft);
  }
}
