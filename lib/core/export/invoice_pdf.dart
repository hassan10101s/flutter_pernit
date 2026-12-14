import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

Future<Uint8List> buildInvoicePdf({
  required ByteData fontData,
  required bool rtl,
  required String title,
  required String number,
  required List<(String, String)> details,
  required List<String> headers,
  required List<List<String>> rows,
  required List<(String, String)> totals,
  String? description,
}) {
  final font = pw.Font.ttf(fontData);
  final direction = rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  const ink = PdfColor.fromInt(0xff091947);
  const blue = PdfColor.fromInt(0xff1648da);
  const tint = PdfColor.fromInt(0xfff1f5fc);
  final pdf = pw.Document(title: number);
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
          color: ink,
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(fontSize: 19, color: PdfColors.white),
            ),
            pw.SizedBox(width: 12),
            pw.Flexible(
              child: pw.Text(
                number,
                textDirection: pw.TextDirection.ltr,
                style: const pw.TextStyle(color: PdfColors.white, fontSize: 13),
              ),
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
        for (final (label, value) in details)
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: tint)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  flex: 2,
                  child: pw.Text(
                    label,
                    style: const pw.TextStyle(color: blue, fontSize: 10),
                  ),
                ),
                pw.Expanded(
                  flex: 3,
                  child: pw.Text(
                    value,
                    textDirection: RegExp(r'[؀-ۿ]').hasMatch(value)
                        ? direction
                        : pw.TextDirection.ltr,
                    style: const pw.TextStyle(color: ink, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        pw.SizedBox(height: 14),
        if (description != null)
          pw.Text(description)
        else
          pw.TableHelper.fromTextArray(
            headerDirection: direction,
            cellAlignment: pw.Alignment.center,
            headerAlignment: pw.Alignment.center,
            cellPadding: const pw.EdgeInsets.symmetric(
              vertical: 9,
              horizontal: 5,
            ),
            headerPadding: const pw.EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 5,
            ),
            tableDirection: direction,
            headerDecoration: const pw.BoxDecoration(color: blue),
            headerStyle: const pw.TextStyle(
              color: PdfColors.white,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(color: ink, fontSize: 10),
            cellDecoration: (_, _, row) =>
                pw.BoxDecoration(color: row.isEven ? tint : PdfColors.white),
            border: null,
            headers: headers,
            data: rows,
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
              for (final (i, (label, value)) in totals.indexed)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 3),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          label,
                          style: pw.TextStyle(
                            fontSize: 11,
                            color: i == totals.length - 1 ? blue : ink,
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Flexible(
                        child: pw.Text(
                          value,
                          textDirection: pw.TextDirection.ltr,
                          style: pw.TextStyle(
                            fontSize: i == totals.length - 1 ? 13 : 11,
                            color: i == totals.length - 1 ? blue : ink,
                          ),
                        ),
                      ),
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
