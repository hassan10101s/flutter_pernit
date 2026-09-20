import '../../../../core/helpers/json_helpers.dart';
import '../../domain/orders_domain.dart';

SalesOrderDetail salesDetailFromJson(Map<String, dynamic> json) {
  return SalesOrderDetail(
    id: readInt(json['id']) ?? 0,
    salesOrderId: readInt(json['sales_order']) ?? 0,
    productId: readInt(json['product']) ?? 0,
    productName:
        readString(json['raw_material_name']) ??
        readString(json['product_name']) ??
        '',
    quantity: readString(json['quantity']) ?? '0',
    loadedQuantity: readString(json['loaded_quantity']) ?? '0',
    priceUnit: readString(json['price_unit']),
  );
}

Map<String, dynamic> salesDetailPayload(SalesOrderDetailDraft draft) {
  return {
    'sales_order': draft.salesOrderId,
    'product': draft.productId,
    'quantity': draft.quantity.trim(),
    'loaded_quantity': draft.loadedQuantity?.trim(),
    'price_unit': draft.priceUnit?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}
