import 'dart:typed_data';

import '../../../../core/helpers/display_decimal.dart';
import '../../../../core/export/invoice_pdf.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../domain/entities/purchase_invoice.dart';

String purchaseAmount(String value) =>
    displayDecimal(ErpDecimal.tryParse(value)?.value ?? value);

String purchaseLineUnit(AppLocalizations l10n, PurchaseInvoiceLine line) =>
    switch (line.unitCode.trim().toLowerCase()) {
      'ton' || 'tonne' || 'mt' || 't' => l10n.ton,
      'kg' || 'kilogram' => l10n.bulkRawSaleKg,
      _ => line.unitCode,
    };

String purchaseLineReceipt(AppLocalizations l10n, PurchaseInvoiceLine line) => [
  line.receiptBatchCode,
  if (line.receiptId case final id?) '${l10n.purchaseInvoiceReceipt} #$id',
].whereType<String>().join(' · ');

String? purchaseStatus(AppLocalizations l10n, InvoiceStatus? status) =>
    switch (status) {
      InvoiceStatus.posted => l10n.invoiceStatusPosted,
      InvoiceStatus.cancelled => l10n.invoiceStatusCancelled,
      InvoiceStatus.draft => l10n.invoiceStatusDraft,
      null => null,
    };

Future<Uint8List> buildPurchaseInvoicePdf(
  PurchaseInvoice invoice,
  AppLocalizations l10n,
  ByteData fontData,
) => buildInvoicePdf(
  fontData: fontData,
  rtl: l10n.localeName.startsWith('ar'),
  title: l10n.purchaseInvoiceDetails,
  number: invoice.invoiceNo,
  details: [
    (l10n.purchaseInvoiceSupplier, invoice.supplierName),
    if (formatDate(invoice.invoiceDate) case final date?)
      (l10n.purchaseInvoiceDate, date),
    if (invoice.externalReference case final reference?)
      (l10n.sourceInvoiceReference, reference),
    if (purchaseStatus(l10n, invoice.status) case final status?) ('', status),
  ],
  description: invoice.lines.isEmpty
      ? invoice.notes ?? l10n.salesInvoiceNoLines
      : null,
  headers: [
    l10n.purchaseInvoiceMaterial,
    l10n.purchaseInvoiceQuantity,
    if (invoice.lines.isNotEmpty &&
        invoice.lines.every((line) => purchaseLineUnit(l10n, line) == l10n.ton))
      l10n.salesInvoiceUnitPrice
    else
      l10n.receiptInvoiceUnitPrice,
    l10n.purchaseInvoiceAmount,
  ],
  rows: [
    for (final line in invoice.lines)
      [
        [?line.materialName, purchaseLineReceipt(l10n, line)].join('\n'),
        '${purchaseAmount(line.quantity)} ${purchaseLineUnit(l10n, line)}',
        '${purchaseAmount(line.unitPrice)} EGP / ${purchaseLineUnit(l10n, line)}',
        '${purchaseAmount(line.totalAmount)} EGP',
      ],
  ],
  totals: [
    (l10n.salesInvoiceSubtotal, '${purchaseAmount(invoice.totalAmount)} EGP'),
    (l10n.salesInvoiceTax, '${purchaseAmount(invoice.taxAmount)} EGP'),
    (l10n.purchaseInvoiceAmount, '${purchaseAmount(invoice.netAmount)} EGP'),
    if (invoice.outstandingAmount case final outstanding?)
      (l10n.salesInvoiceOutstanding, '${purchaseAmount(outstanding)} EGP'),
  ],
);
