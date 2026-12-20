import 'package:equatable/equatable.dart';

class SalesInvoice extends Equatable {
  final int id;
  final String invoiceNo;
  final String? externalReference;
  final bool isExternal;
  final String? notes;
  final String? sourceType;
  final int? sourceLoadingId;
  final int? rawMaterialSaleId;
  final int? salesOrder;
  final int customer;
  final String customerName;
  final DateTime? invoiceDate;
  final String currencyCode;
  final String? exchangeRate;
  final String totalAmount;
  final String discountPercentage;
  final String discountAmount;
  final String taxPercentage;
  final String taxAmount;
  final String netAmount;
  final String baseTotalAmount;
  final String baseDiscountAmount;
  final String baseTaxAmount;
  final String baseNetAmount;
  final String status;
  final String? paidAmount;
  final String? creditedAmount;
  final String? outstandingAmount;
  final List<SalesInvoiceLine> lines;

  const SalesInvoice({
    required this.id,
    required this.invoiceNo,
    this.externalReference,
    this.isExternal = false,
    this.notes,
    this.sourceType,
    this.sourceLoadingId,
    this.rawMaterialSaleId,
    this.salesOrder,
    required this.customer,
    required this.customerName,
    this.invoiceDate,
    required this.currencyCode,
    this.exchangeRate,
    required this.totalAmount,
    required this.discountPercentage,
    required this.discountAmount,
    required this.taxPercentage,
    required this.taxAmount,
    required this.netAmount,
    required this.baseTotalAmount,
    required this.baseDiscountAmount,
    required this.baseTaxAmount,
    required this.baseNetAmount,
    required this.status,
    this.paidAmount,
    this.creditedAmount,
    this.outstandingAmount,
    this.lines = const [],
  });

  /// أسماء/أنواع المنتجات المميزة في بنود الفاتورة بترتيب ظهورها.
  List<String> get productNames {
    final seen = <String>{};
    return [
      for (final line in lines)
        if (line.description.trim().isNotEmpty)
          if (seen.add(line.description.trim())) line.description.trim(),
    ];
  }

  @override
  List<Object?> get props => [
    id,
    invoiceNo,
    externalReference,
    isExternal,
    notes,
    sourceType,
    sourceLoadingId,
    rawMaterialSaleId,
    salesOrder,
    customer,
    customerName,
    invoiceDate,
    currencyCode,
    exchangeRate,
    totalAmount,
    discountPercentage,
    discountAmount,
    taxPercentage,
    taxAmount,
    netAmount,
    baseTotalAmount,
    baseDiscountAmount,
    baseTaxAmount,
    baseNetAmount,
    status,
    paidAmount,
    creditedAmount,
    outstandingAmount,
    lines,
  ];
}

class SalesInvoiceLine extends Equatable {
  final int id;
  final int lineNumber;
  final String itemType;
  final int? productId;
  final int? rawMaterialId;
  final String description;
  final String quantityTons;
  final String? unitPrice;
  final String totalAmount;
  final String discountAmount;
  final String taxAmount;
  final String netAmount;

  const SalesInvoiceLine({
    required this.id,
    required this.lineNumber,
    required this.itemType,
    this.productId,
    this.rawMaterialId,
    required this.description,
    required this.quantityTons,
    this.unitPrice,
    required this.totalAmount,
    required this.discountAmount,
    required this.taxAmount,
    required this.netAmount,
  });

  @override
  List<Object?> get props => [
    id,
    lineNumber,
    itemType,
    productId,
    rawMaterialId,
    description,
    quantityTons,
    unitPrice,
    totalAmount,
    discountAmount,
    taxAmount,
    netAmount,
  ];
}

class SalesInvoicePage extends Equatable {
  final List<SalesInvoice> items;
  final int totalCount;
  final bool hasMore;

  const SalesInvoicePage({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, totalCount, hasMore];
}

class SalesInvoiceLinePrice extends Equatable {
  final int lineId;
  final String unitPrice;

  const SalesInvoiceLinePrice({required this.lineId, required this.unitPrice});

  @override
  List<Object?> get props => [lineId, unitPrice];
}

class SalesInvoicePricing extends Equatable {
  final String currencyCode;
  final String? exchangeRate;
  final String discountPercentage;
  final String taxPercentage;
  final List<SalesInvoiceLinePrice> linePrices;

  const SalesInvoicePricing({
    required this.currencyCode,
    this.exchangeRate,
    required this.discountPercentage,
    required this.taxPercentage,
    required this.linePrices,
  });

  @override
  List<Object?> get props => [
    currencyCode,
    exchangeRate,
    discountPercentage,
    taxPercentage,
    linePrices,
  ];
}
