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
  const ink = PdfColor.fromInt(0xff162839);
  const blue = PdfColor.fromInt(0xff15597a);
  const tint = PdfColor.fromInt(0xffeaf4f8);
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
          color: tint,
          borderRadius: pw.BorderRadius.circular(10),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(title, style: pw.TextStyle(fontSize: 19, color: ink)),
            pw.Text(
              number,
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
        for (final (label, value) in details) pw.Text('$label  $value'),
        pw.SizedBox(height: 14),
        if (description != null)
          pw.Text(description)
        else
          pw.TableHelper.fromTextArray(
            headerDirection: direction,
            tableDirection: direction,
            headerDecoration: const pw.BoxDecoration(color: blue),
            headerStyle: const pw.TextStyle(
              color: PdfColors.white,
              fontSize: 9,
            ),
            cellStyle: const pw.TextStyle(color: ink, fontSize: 9),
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
