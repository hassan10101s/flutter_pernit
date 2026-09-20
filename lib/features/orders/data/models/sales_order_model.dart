import '../../../../core/helpers/json_helpers.dart';
import '../../domain/orders_domain.dart';

SalesOrder salesOrderFromJson(Map<String, dynamic> json) {
  return SalesOrder(
    id: readInt(json['id']) ?? 0,
    orderNo: readString(json['order_no']) ?? '',
    customerId: readInt(json['customer']) ?? 0,
    customerName: readString(json['customer_name']) ?? '',
    warehouseSourceId: readInt(json['warehouse_source']) ?? 0,
    warehouseSourceName: readString(json['warehouse_source_name']),
    status: readString(json['status']) ?? 'draft',
    deliveryDate: readDate(json['delivery_date']),
    totalOrdered: readString(json['total_ordered']),
    totalLoaded: readString(json['total_loaded']),
    notes: readString(json['notes']),
    createdAt: readDate(json['created_at']),
    updatedAt: readDate(json['updated_at']),
  );
}

Map<String, dynamic> salesOrderPayload(SalesOrderDraft draft) {
  return {
    'order_no': draft.orderNo.trim(),
    'customer': draft.customerId,
    'warehouse_source': draft.warehouseSourceId,
    'status': draft.status.trim(),
    'delivery_date': formatDate(draft.deliveryDate),
    'total_ordered': draft.totalOrdered?.trim(),
    'total_loaded': draft.totalLoaded?.trim(),
    'notes': draft.notes?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}
