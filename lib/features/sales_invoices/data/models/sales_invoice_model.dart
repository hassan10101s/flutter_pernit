import '../../../../core/helpers/json_helpers.dart';
import '../../domain/entities/sales_invoice.dart';

class SalesInvoiceModel extends SalesInvoice {
  const SalesInvoiceModel({
    required super.id,
    required super.invoiceNo,
    super.externalReference,
    super.isExternal,
    super.notes,
    super.sourceType,
    super.sourceLoadingId,
    super.rawMaterialSaleId,
    super.salesOrder,
    required super.customer,
    required super.customerName,
    super.invoiceDate,
    required super.currencyCode,
    super.exchangeRate,
    required super.totalAmount,
    required super.discountPercentage,
    required super.discountAmount,
    required super.taxPercentage,
    required super.taxAmount,
    required super.netAmount,
    required super.baseTotalAmount,
    required super.baseDiscountAmount,
    required super.baseTaxAmount,
    required super.baseNetAmount,
    required super.status,
    super.paidAmount,
    super.creditedAmount,
    super.outstandingAmount,
    super.lines,
  });

  factory SalesInvoiceModel.fromJson(Map<String, dynamic> json) {
    final rawLines = json['lines'];
    if (rawLines is! List<dynamic>) {
      throw const FormatException('Expected sales invoice lines list.');
    }
    final lines = <SalesInvoiceLine>[];
    for (final line in rawLines) {
      if (line is! Map<String, dynamic>) {
        throw const FormatException('Expected sales invoice line object.');
      }
      lines.add(SalesInvoiceLineModel.fromJson(line));
    }

    return SalesInvoiceModel(
      id: _requiredInt(json, 'id'),
      invoiceNo: _requiredString(json, 'invoice_no'),
      externalReference: readString(json['external_reference']),
      isExternal: json['is_external'] == true,
      notes: readString(json['notes']),
      sourceType: _requiredString(json, 'source_type'),
      sourceLoadingId: readInt(json['source_loading']),
      rawMaterialSaleId: readInt(json['raw_material_sale']),
      salesOrder: readInt(json['sales_order']),
      customer: _requiredInt(json, 'customer'),
      customerName: _requiredString(json, 'customer_name'),
      invoiceDate: _requiredDate(json, 'invoice_date'),
      currencyCode: _requiredString(json, 'currency_code'),
      exchangeRate: _requiredString(json, 'exchange_rate'),
      totalAmount: _requiredString(json, 'total_amount'),
      discountPercentage: _requiredString(json, 'discount_percentage'),
      discountAmount: _requiredString(json, 'discount_amount'),
      taxPercentage: _requiredString(json, 'tax_percentage'),
      taxAmount: _requiredString(json, 'tax_amount'),
      netAmount: _requiredString(json, 'net_amount'),
      baseTotalAmount: _requiredString(json, 'base_total_amount'),
      baseDiscountAmount: _requiredString(json, 'base_discount_amount'),
      baseTaxAmount: _requiredString(json, 'base_tax_amount'),
      baseNetAmount: _requiredString(json, 'base_net_amount'),
      status: _requiredString(json, 'status'),
      paidAmount: readString(json['paid_amount']),
      creditedAmount: readString(json['credited_amount']),
      outstandingAmount: readString(json['outstanding_amount']),
      lines: lines,
    );
  }
}

class SalesInvoiceLineModel extends SalesInvoiceLine {
  const SalesInvoiceLineModel({
    required super.id,
    required super.lineNumber,
    required super.itemType,
    super.productId,
    super.rawMaterialId,
    required super.description,
    required super.quantityTons,
    super.unitPrice,
    required super.totalAmount,
    required super.discountAmount,
    required super.taxAmount,
    required super.netAmount,
  });

  factory SalesInvoiceLineModel.fromJson(Map<String, dynamic> json) {
    return SalesInvoiceLineModel(
      id: _requiredInt(json, 'id'),
      lineNumber: _requiredInt(json, 'line_number'),
      itemType: _requiredString(json, 'item_type'),
      productId: readInt(json['product']),
      rawMaterialId: readInt(json['raw_material']),
      description: _requiredString(json, 'description'),
      quantityTons: _requiredString(json, 'quantity_tons'),
      unitPrice: readString(json['unit_price']),
      totalAmount: _requiredString(json, 'total_amount'),
      discountAmount: _requiredString(json, 'discount_amount'),
      taxAmount: _requiredString(json, 'tax_amount'),
      netAmount: _requiredString(json, 'net_amount'),
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  return readString(json[key]) ??
      (throw FormatException('Missing or invalid sales invoice field: $key'));
}

int _requiredInt(Map<String, dynamic> json, String key) {
  return readInt(json[key]) ??
      (throw FormatException('Missing or invalid sales invoice field: $key'));
}

DateTime _requiredDate(Map<String, dynamic> json, String key) {
  return readDate(json[key]) ??
      (throw FormatException('Missing or invalid sales invoice field: $key'));
}
