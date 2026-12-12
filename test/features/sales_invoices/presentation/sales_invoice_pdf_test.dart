import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_pernit/core/localization/generated/app_localizations_ar.dart';
import 'package:flutter_pernit/features/sales_invoices/domain/entities/sales_invoice.dart';
import 'package:flutter_pernit/features/sales_invoices/presentation/widgets/sales_invoice_pdf.dart';

void main() {
  test(
    'renders a posted and settled Arabic invoice with the bundled font',
    () async {
      final invoice = SalesInvoice(
        id: 1,
        invoiceNo: 'DEMO-001',
        customer: 1,
        customerName: 'عميل تجريبي',
        invoiceDate: DateTime(2026, 12, 12),
        currencyCode: 'EGP',
        totalAmount: '2000.00',
        discountPercentage: '0',
        discountAmount: '0.00',
        taxPercentage: '0',
        taxAmount: '0.00',
        netAmount: '2000.00',
        baseTotalAmount: '2000.00',
        baseDiscountAmount: '0.00',
        baseTaxAmount: '0.00',
        baseNetAmount: '2000.00',
        status: 'posted',
        paidAmount: '2000.00',
        creditedAmount: '0.00',
        outstandingAmount: '0.00',
        lines: const [
          SalesInvoiceLine(
            id: 1,
            lineNumber: 1,
            itemType: 'product',
            description: 'منتج تام معبأ',
            quantityTons: '0.500',
            unitPrice: '4000.00',
            totalAmount: '2000.00',
            discountAmount: '0.00',
            taxAmount: '0.00',
            netAmount: '2000.00',
          ),
        ],
      );
      final font = File('assets/fonts/Cairo-Bold.ttf').readAsBytesSync();
      final bytes = await buildSalesInvoicePdf(
        invoice,
        AppLocalizationsAr(),
        font.buffer.asByteData(),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
      if (Platform.environment['PERNIT_INVOICE_SAMPLE_PATH'] case final path?) {
        File(path).writeAsBytesSync(bytes);
      }
    },
  );
}
