import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_code.dart';
import '../entities/product.dart';
import '../entities/product_draft.dart';
import '../repos/catalog_repository.dart';

class SaveProductUseCase {
  final CatalogRepository _repository;
  const SaveProductUseCase(this._repository);
  Future<ApiResult<Product>> call(ProductDraft draft, {int? id}) {
    if (!draft.isValid) {
      return Future.value(const ApiFailure<Product>(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      ));
    }
    return id == null
        ? _repository.createProduct(draft)
        : _repository.updateProduct(id, draft);
  }
}
