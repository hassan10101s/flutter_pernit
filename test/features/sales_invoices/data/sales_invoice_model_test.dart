import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_pernit/features/purchase_invoices/data/models/purchase_invoice_model.dart';
import 'package:flutter_pernit/features/sales_invoices/data/models/sales_invoice_model.dart';

void main() {
  test('rejects invoice responses missing required totals', () {
    expect(
      () => SalesInvoiceModel.fromJson({
        'id': 93,
        'invoice_no': 'INV-93',
        'lines': [],
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('maps invoice header, decimal strings, and lines from the API', () {
    final invoice = SalesInvoiceModel.fromJson({
      'id': 93,
      'invoice_no': 'INV-93',
      'source_type': 'finished_goods_loading',
      'source_loading': 58,
      'raw_material_sale': null,
      'customer': 12,
      'customer_name': 'Delta Customer',
      'invoice_date': '2026-12-09',
      'currency_code': 'EGP',
      'exchange_rate': '1.000000',
      'total_amount': '30000.000000',
      'discount_percentage': '10.0000',
      'discount_amount': '3000.000000',
      'tax_percentage': '14.0000',
      'tax_amount': '3780.000000',
      'net_amount': '30780.000000',
      'base_total_amount': '30000.000000',
      'base_discount_amount': '3000.000000',
      'base_tax_amount': '3780.000000',
      'base_net_amount': '30780.000000',
      'status': 'posted',
      'paid_amount': '30780.000000',
      'credited_amount': '0.000000',
      'outstanding_amount': '0.000000',
      'lines': [
        {
          'id': 101,
          'line_number': 1,
          'item_type': 'product',
          'product': 8,
          'raw_material': null,
          'description': 'Finished product',
          'quantity_tons': '2.500000',
          'unit_price': '12000.000000',
          'total_amount': '30000.000000',
          'discount_amount': '3000.000000',
          'tax_amount': '3780.000000',
          'net_amount': '30780.000000',
        },
      ],
    });

    expect(invoice.id, 93);
    expect(invoice.sourceLoadingId, 58);
    expect(invoice.currencyCode, 'EGP');
    expect(invoice.netAmount, '30780.000000');
    expect(invoice.paidAmount, '30780.000000');
    expect(invoice.creditedAmount, '0.000000');
    expect(invoice.outstandingAmount, '0.000000');
    expect(invoice.lines.single.id, 101);
    expect(invoice.lines.single.productId, 8);
    expect(invoice.lines.single.quantityTons, '2.500000');
    expect(invoice.lines.single.unitPrice, '12000.000000');
    expect(invoice.productNames, ['Finished product']);
  });

  test('purchase invoice exposes distinct material names in line order', () {
    final invoice = PurchaseInvoiceModel.fromJson({
      'id': 7,
      'invoice_no': 'PIN-7',
      'supplier': 3,
      'supplier_name': 'Supplier Co',
      'invoice_date': '2026-12-01',
      'total_amount': '100',
      'tax_amount': '0',
      'net_amount': '100',
      'outstanding_amount': '40',
      'status': 'posted',
      'lines': [
        {
          'material_name': 'Corn',
          'quantity': '10',
          'unit_code': 'ton',
          'unit_price': '5',
          'total_amount': '50',
        },
        {
          'material_name': 'Corn',
          'quantity': '10',
          'unit_code': 'ton',
          'unit_price': '5',
          'total_amount': '50',
        },
        {
          'material_name': 'Soy',
          'quantity': '1',
          'unit_code': 'ton',
          'unit_price': '5',
          'total_amount': '5',
        },
      ],
    });

    expect(invoice.materialNames, ['Corn', 'Soy']);
  });
}
