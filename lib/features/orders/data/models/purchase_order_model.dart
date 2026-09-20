import '../../../../core/helpers/json_helpers.dart';
import '../../domain/orders_domain.dart';

PurchaseOrder purchaseOrderFromJson(Map<String, dynamic> json) {
  return PurchaseOrder(
    id: readInt(json['id']) ?? 0,
    supplierId: readInt(json['supplier']) ?? 0,
    supplierName: readString(json['supplier_name']) ?? '',
    status: readString(json['status']) ?? 'draft',
    expectedDate: readDate(json['expected_date']),
    totalAmount: readString(json['total_amount']) ?? '0',
    totalQuantity: readString(json['total_quantity']) ?? '0',
    notes: readString(json['notes']),
    isClosed: json['is_closed'] == true,
    closedAt: readDate(json['closed_at']),
    closedByUsername: readString(json['closed_by_username']),
    closeReason: readString(json['close_reason']),
    createdById: readInt(json['created_by']),
    createdByUsername: readString(json['created_by_username']),
    createdAt: readDate(json['created_at']),
    updatedAt: readDate(json['updated_at']),
  );
}

Map<String, dynamic> purchaseOrderPayload(PurchaseOrderDraft draft) {
  return {
    'supplier': draft.supplierId,
    'status': draft.status,
    'expected_date': formatDate(draft.expectedDate),
    'notes': draft.notes?.trim(),
  }..removeWhere((_, value) => value == null || value == '');
}
