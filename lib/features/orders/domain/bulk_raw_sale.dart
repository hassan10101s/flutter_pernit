import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/value_objects/erp_decimal.dart';

enum BulkSaleUnit { ton, kg }

class BulkStockSource {
  final int id;
  final String label;
  final ErpDecimal availableKg;
  const BulkStockSource(this.id, this.label, this.availableKg);
  bool covers(ErpDecimal quantity, BulkSaleUnit unit) {
    final kg = unit == BulkSaleUnit.ton
        ? ErpDecimal.tryParseLocalizedTonsAsKg(quantity.value)
        : quantity;
    return kg != null && kg.isPositive && kg.compareTo(availableKg) <= 0;
  }
}

class BulkRawSaleDraft {
  final int customerId;
  final int materialId;
  final int warehouseId;
  final int? siloId;
  final ErpDecimal quantity;
  final BulkSaleUnit unit;
  final String vehicle;
  final String driver;
  final String reason;

  const BulkRawSaleDraft({
    required this.customerId,
    required this.materialId,
    required this.warehouseId,
    this.siloId,
    required this.quantity,
    required this.unit,
    required this.vehicle,
    required this.driver,
    required this.reason,
  });

  static bool validQuantity(ErpDecimal? quantity, BulkSaleUnit unit) {
    if (quantity == null || !quantity.isPositive) return false;
    final parts = quantity.value.split('.');
    final scale = parts.length == 2 ? parts.last.length : 0;
    return parts.first.length <= (unit == BulkSaleUnit.ton ? 9 : 12) &&
        scale <= (unit == BulkSaleUnit.ton ? 6 : 3);
  }

  bool get isValid =>
      customerId > 0 &&
      materialId > 0 &&
      warehouseId > 0 &&
      (siloId ?? 0) > 0 &&
      validQuantity(quantity, unit) &&
      vehicle.length <= 64 &&
      driver.length <= 128 &&
      reason.trim().isNotEmpty;
}

class BulkRawSaleReceipt {
  final String number;

  const BulkRawSaleReceipt({required this.number});
}

abstract interface class BulkRawSaleRepository {
  Future<ApiResult<BulkRawSaleReceipt>> submit(
    BulkRawSaleDraft draft,
    String key,
  );
}

class CompleteBulkRawSale {
  final BulkRawSaleRepository _repository;

  const CompleteBulkRawSale(this._repository);

  Future<ApiResult<BulkRawSaleReceipt>> call(
    BulkRawSaleDraft draft,
    String key,
  ) async {
    if (!draft.isValid) {
      return const ApiFailure(
        Failure(code: FailureCode.validation, messageKey: 'failureValidation'),
      );
    }
    return _repository.submit(draft, key);
  }
}
