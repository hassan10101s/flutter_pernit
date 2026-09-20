import '../../../../core/helpers/json_helpers.dart';
import '../../domain/orders_domain.dart';

PurchaseOrderDetail purchaseDetailFromJson(Map<String, dynamic> json) {
  return PurchaseOrderDetail(
    id: readInt(json['id']) ?? 0,
    purchaseOrderId: readInt(json['purchase_order']) ?? 0,
    rawMaterialId: readInt(json['raw_material']) ?? 0,
    rawMaterialName: readString(json['raw_material_name']) ?? '',
    unitId: readInt(json['unit']) ?? 0,
    unitName: readString(json['unit_name']) ?? '',
    quantity: readString(json['quantity']) ?? '0',
    receivedQuantity: readString(json['received_quantity']) ?? '0',
    available: readString(json['available']) ?? '0',
    priceUnit: readString(json['price_unit']),
    supplierName: readString(json['supplier_name']),
    purchaseOrderIsClosed: json['purchase_order_is_closed'] == true,
  );
}

Map<String, dynamic> purchaseDetailPayload(PurchaseOrderDetailDraft draft) {
  return {
    'purchase_order': draft.purchaseOrderId,
    'raw_material': draft.rawMaterialId,
    'quantity': draft.quantity.trim(),
    'unit': draft.unitId,
    'price_unit': draft.priceUnit?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}
