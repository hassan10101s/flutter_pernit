import '../../../../design_system/tokens/pernit_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/presentation/screens/payment_form_screen.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../../domain/repos/purchase_invoice_repository.dart';
import 'purchase_invoice_document.dart';

class PurchaseInvoiceDetailScreen extends StatefulWidget {
  final int invoiceId;

  const PurchaseInvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  State<PurchaseInvoiceDetailScreen> createState() =>
      _PurchaseInvoiceDetailScreenState();
}

class _PurchaseInvoiceDetailScreenState
    extends State<PurchaseInvoiceDetailScreen> {
  late Future<ApiResult<PurchaseInvoice>> _invoice;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _invoice = _fetch();
  }

  Future<ApiResult<PurchaseInvoice>> _fetch() =>
      sl<PurchaseInvoiceRepository>().fetchPurchaseInvoice(widget.invoiceId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.purchaseInvoiceDetails)),
      body: FutureBuilder<ApiResult<PurchaseInvoice>>(
        future: _invoice,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return switch (snapshot.data) {
            ApiSuccess(:final data) => _body(context, l10n, data),
            ApiFailure(:final failure) => PernitErrorView(
              message: FailureMessageLocalizer.messageForFailure(l10n, failure),
              actionLabel: l10n.commonRetry,
              onRetry: () => setState(() => _invoice = _fetch()),
            ),
            null => PernitErrorView(
              message: l10n.failureUnknown,
              actionLabel: l10n.commonRetry,
              onRetry: () => setState(() => _invoice = _fetch()),
            ),
          };
        },
      ),
    );
  }

  /// المتبقّي الفعلي: من الخادم إن وُجد، وإلا صافي الفاتورة كاملًا.
  String? _effectiveOutstanding(PurchaseInvoice invoice) {
    final outstanding = invoice.outstandingAmount;
    if (outstanding != null) return outstanding;
    return (ErpDecimal.tryParse(invoice.netAmount)?.isPositive ?? false)
        ? invoice.netAmount
        : null;
  }

  bool _canPaySupplier(PurchaseInvoice invoice) =>
      invoice.status == InvoiceStatus.posted &&
      hasPermission(Permissions.addPayment) &&
      (ErpDecimal.tryParse(_effectiveOutstanding(invoice) ?? '')?.isPositive ??
          false);

  Future<void> _paySupplier(PurchaseInvoice invoice) async {
    final l10n = AppLocalizations.of(context)!;
    final payment = await openInvoicePayment(
      context,
      invoiceId: invoice.id,
      invoiceNo: invoice.invoiceNo,
      invoiceType: 'purchase',
      partyName: invoice.supplierName,
      currencyCode: 'EGP',
      outstandingAmount: _effectiveOutstanding(invoice),
      canPost: hasPermission(Permissions.postPayment),
    );
    if (!mounted) return;
    setState(() => _invoice = _fetch());
    if (payment?.status == PaymentStatus.posted) {
      PernitFeedback.success(context, l10n.paymentPosted);
    }
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    PurchaseInvoice invoice,
  ) {
    final theme = Theme.of(context);
    final posted = invoice.status == InvoiceStatus.posted;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      invoice.invoiceNo,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (purchaseStatus(l10n, invoice.status) case final status?)
                      PernitStatusBadge(
                        label: status,
                        tone: posted
                            ? PernitStatusBadgeTone.success
                            : PernitStatusBadgeTone.neutral,
                        minWidth: 0,
                      ),
                  ],
                ),
                if (invoice.materialNames.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.invoiceMaterials(invoice.materialNames.join('، ')),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: PernitColors.primaryDark,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                _Fact(l10n.purchaseInvoiceSupplier, invoice.supplierName),
                if (formatDate(invoice.invoiceDate) case final date?)
                  _Fact(l10n.purchaseInvoiceDate, date),
                if (invoice.externalReference case final reference?)
                  _Fact(l10n.sourceInvoiceReference, reference),
              ],
            ),
          ),
        ),
        for (final line in invoice.lines)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (line.materialName case final material?)
                    Text(material, style: theme.textTheme.titleSmall),
                  Text(purchaseLineReceipt(l10n, line)),
                  const SizedBox(height: 8),
                  _Fact(
                    l10n.purchaseInvoiceQuantity,
                    '${purchaseAmount(line.quantity)} ${purchaseLineUnit(l10n, line)}',
                  ),
                  _Fact(
                    purchaseLineUnit(l10n, line) == l10n.ton
                        ? l10n.salesInvoiceUnitPrice
                        : l10n.receiptInvoiceUnitPrice,
                    '${purchaseAmount(line.unitPrice)} EGP / ${purchaseLineUnit(l10n, line)}',
                  ),
                  _Fact(
                    l10n.purchaseInvoiceAmount,
                    '${purchaseAmount(line.totalAmount)} EGP',
                  ),
                ],
              ),
            ),
          ),
        if (invoice.lines.isEmpty)
          if (invoice.notes case final description?)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(description),
            ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Fact(
                  l10n.salesInvoiceSubtotal,
                  '${purchaseAmount(invoice.totalAmount)} EGP',
                ),
                _Fact(
                  l10n.salesInvoiceTax,
                  '${purchaseAmount(invoice.taxAmount)} EGP',
                ),
                const Divider(),
                _Fact(
                  l10n.purchaseInvoiceAmount,
                  '${purchaseAmount(invoice.netAmount)} EGP',
                ),
                if (invoice.outstandingAmount case final outstanding?)
                  _Fact(
                    l10n.salesInvoiceOutstanding,
                    '${purchaseAmount(outstanding)} EGP',
                  ),
              ],
            ),
          ),
        ),
        if (_canPaySupplier(invoice)) ...[
          const SizedBox(height: 12),
          PernitButton(
            label: l10n.paymentPaySupplier,
            icon: Icons.payments_outlined,
            onPressed: () => _paySupplier(invoice),
          ),
        ],
        if (posted) ...[
          const SizedBox(height: 12),
          PernitButton(
            label: l10n.salesInvoiceSharePdf,
            icon: Icons.picture_as_pdf_outlined,
            isLoading: _sharing,
            onPressed: _sharing ? null : () => _share(invoice, l10n),
          ),
        ],
      ],
    );
  }

  Future<void> _share(PurchaseInvoice invoice, AppLocalizations l10n) async {
    setState(() => _sharing = true);
    try {
      final font = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');
      final bytes = await buildPurchaseInvoicePdf(invoice, l10n, font);
      if (!mounted) return;
      final number = invoice.invoiceNo.replaceAll(
        RegExp(r'[^a-zA-Z0-9_-]'),
        '_',
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'supplier-invoice-$number.pdf',
      );
    } catch (_) {
      if (mounted) PernitFeedback.error(context, l10n.salesInvoicePdfError);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: PernitColors.primaryDark),
          ),
        ),
      ],
    ),
  );
}
