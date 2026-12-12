import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/sales_invoice.dart';
import 'sales_invoice_pdf.dart';

class SalesInvoicePdfButton extends StatefulWidget {
  final SalesInvoice invoice;

  const SalesInvoicePdfButton({super.key, required this.invoice});

  @override
  State<SalesInvoicePdfButton> createState() => _SalesInvoicePdfButtonState();
}

class _SalesInvoicePdfButtonState extends State<SalesInvoicePdfButton> {
  bool _working = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PernitButton(
      label: l10n.salesInvoiceSharePdf,
      icon: Icons.picture_as_pdf_outlined,
      isLoading: _working,
      onPressed: _working ? null : () => _share(l10n),
    );
  }

  Future<void> _share(AppLocalizations l10n) async {
    setState(() => _working = true);
    try {
      final font = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
      final bytes = await buildSalesInvoicePdf(widget.invoice, l10n, font);
      if (!mounted) return;
      final number = widget.invoice.invoiceNo.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '_',
      );
      await Printing.sharePdf(bytes: bytes, filename: 'invoice-$number.pdf');
    } catch (_) {
      if (mounted) PernitFeedback.error(context, l10n.salesInvoicePdfError);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }
}
