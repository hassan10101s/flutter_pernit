import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../domain/entities/sales_invoice.dart';

Future<Uint8List> buildSalesInvoicePdf(
  SalesInvoice invoice,
  AppLocalizations l10n,
  ByteData fontData,
) {
  final font = pw.Font.ttf(fontData);
  final rtl = l10n.localeName.startsWith('ar');
  final direction = rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  const ink = PdfColor.fromInt(0xff162839);
  const blue = PdfColor.fromInt(0xff15597a);
  const tint = PdfColor.fromInt(0xffeaf4f8);
  final pdf = pw.Document(title: invoice.invoiceNo);
  String money(String value) => '$value ${invoice.currencyCode}';

  final totals = <(String, String)>[
    (l10n.salesInvoiceSubtotal, money(invoice.totalAmount)),
    (
      l10n.salesInvoiceDiscount,
      '${money(invoice.discountAmount)} (${invoice.discountPercentage}%)',
    ),
    (
      l10n.salesInvoiceTax,
      '${money(invoice.taxAmount)} (${invoice.taxPercentage}%)',
    ),
    (l10n.salesInvoiceNet, money(invoice.netAmount)),
    if (invoice.currencyCode != 'EGP') ...[
      if (invoice.exchangeRate case final rate?)
        (l10n.salesInvoiceExchangeRate, rate),
      (l10n.salesInvoiceBaseNet, '${invoice.baseNetAmount} EGP'),
    ],
    if (invoice.paidAmount case final paid?)
      (l10n.salesInvoicePaid, money(paid)),
    if (invoice.creditedAmount case final credit?)
      (l10n.salesInvoiceCredits, money(credit)),
    if (invoice.outstandingAmount case final outstanding?)
      (l10n.salesInvoiceOutstanding, money(outstanding)),
  ];
  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      textDirection: direction,
      theme: pw.ThemeData.withFont(base: font, bold: font),
      header: (_) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 14),
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: tint,
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              l10n.salesInvoiceDetails,
              style: pw.TextStyle(fontSize: 19, color: ink),
            ),
            pw.Text(
              invoice.invoiceNo,
              textDirection: pw.TextDirection.ltr,
              style: pw.TextStyle(color: blue),
            ),
          ],
        ),
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.center,
        child: pw.Text(
          '${context.pageNumber} / ${context.pagesCount}',
          textDirection: pw.TextDirection.ltr,
        ),
      ),
      build: (_) => [
        pw.Text('${l10n.salesInvoiceCustomer}  ${invoice.customerName}'),
        if (invoice.invoiceDate case final date?)
          pw.Text('${l10n.salesInvoiceDate}  ${formatDate(date)}'),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headerDirection: direction,
          tableDirection: direction,
          headerDecoration: const pw.BoxDecoration(color: blue),
          headerStyle: const pw.TextStyle(color: PdfColors.white, fontSize: 9),
          cellStyle: const pw.TextStyle(color: ink, fontSize: 9),
          cellDecoration: (_, _, row) =>
              pw.BoxDecoration(color: row.isEven ? tint : PdfColors.white),
          border: null,
          headers: [
            l10n.salesInvoiceLines,
            l10n.salesInvoiceQuantityTons,
            l10n.salesInvoiceUnitPrice,
            l10n.salesInvoiceLineNet,
          ],
          data: [
            for (final line in invoice.lines)
              [
                line.description,
                line.quantityTons,
                line.unitPrice ?? '—',
                money(line.netAmount),
              ],
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: tint,
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Column(
            children: [
              for (final (label, value) in totals)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(label),
                      pw.Text(value, textDirection: pw.TextDirection.ltr),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
  return pdf.save();
}
