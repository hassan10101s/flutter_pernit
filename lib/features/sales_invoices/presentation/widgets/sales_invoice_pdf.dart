import 'dart:typed_data';

import '../../../../core/helpers/display_decimal.dart';
import '../../../../core/export/invoice_pdf.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../domain/entities/sales_invoice.dart';

Future<Uint8List> buildSalesInvoicePdf(
  SalesInvoice invoice,
  AppLocalizations l10n,
  ByteData fontData,
) {
  String money(String value) =>
      '${displayCompactDecimal(value)} ${invoice.currencyCode}';

  final totals = <(String, String)>[
    (l10n.salesInvoiceSubtotal, money(invoice.totalAmount)),
    (
      l10n.salesInvoiceDiscount,
      '${money(invoice.discountAmount)} (${displayCompactDecimal(invoice.discountPercentage)}%)',
    ),
    (
      l10n.salesInvoiceTax,
      '${money(invoice.taxAmount)} (${displayCompactDecimal(invoice.taxPercentage)}%)',
    ),
    (l10n.salesInvoiceNet, money(invoice.netAmount)),
    if (invoice.currencyCode != 'EGP') ...[
      if (invoice.exchangeRate case final rate?)
        (l10n.salesInvoiceExchangeRate, rate),
      (
        l10n.salesInvoiceBaseNet,
        '${displayCompactDecimal(invoice.baseNetAmount)} EGP',
      ),
    ],
    if (invoice.paidAmount case final paid?)
      (l10n.salesInvoicePaid, money(paid)),
    if (invoice.creditedAmount case final credit?)
      (l10n.salesInvoiceCredits, money(credit)),
    if (invoice.outstandingAmount case final outstanding?)
      (l10n.salesInvoiceOutstanding, money(outstanding)),
  ];
  return buildInvoicePdf(
    fontData: fontData,
    rtl: l10n.localeName.startsWith('ar'),
    title: l10n.salesInvoiceDetails,
    number: invoice.invoiceNo,
    details: [
      (l10n.salesInvoiceCustomer, invoice.customerName),
      if (formatDate(invoice.invoiceDate) case final date?)
        (l10n.salesInvoiceDate, date),
      if (invoice.externalReference case final reference?)
        (l10n.sourceInvoiceReference, reference),
    ],
    description: invoice.isExternal
        ? invoice.notes ?? l10n.externalInvoiceLabel
        : null,
    headers: [
      l10n.salesInvoiceLines,
      l10n.salesInvoiceQuantityTons,
      l10n.salesInvoiceUnitPrice,
      l10n.salesInvoiceLineNet,
    ],
    rows: [
      for (final line in invoice.lines)
        [
          line.description,
          displayCompactDecimal(line.quantityTons),
          displayCompactDecimal(line.unitPrice ?? '—'),
          money(line.netAmount),
        ],
    ],
    totals: totals,
  );
}
