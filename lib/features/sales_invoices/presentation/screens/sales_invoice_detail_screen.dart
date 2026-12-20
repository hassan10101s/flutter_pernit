import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/display_decimal.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../../auth/presentation/bloc/auth_session_state.dart';
import '../../../payments/domain/entities/payment.dart';
import '../../../payments/presentation/bloc/payment_cubit.dart';
import '../../../payments/presentation/screens/payment_form_screen.dart';
import '../../domain/entities/sales_invoice.dart';
import '../bloc/sales_invoice_detail_cubit.dart';
import '../bloc/sales_invoice_detail_state.dart';
import '../widgets/sales_invoice_pdf_button.dart';

class SalesInvoiceDetailScreen extends StatelessWidget {
  final int invoiceId;

  const SalesInvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.salesInvoiceDetails)),
      body: BlocConsumer<SalesInvoiceDetailCubit, SalesInvoiceDetailState>(
        listener: (context, state) {
          final failure = state.failure;
          if (failure != null && state.invoice != null) {
            PernitFeedback.error(
              context,
              FailureMessageLocalizer.messageForFailure(l10n, failure),
            );
          }
        },
        builder: (context, state) {
          final invoice = state.invoice?.id == invoiceId ? state.invoice : null;
          if (invoice == null) {
            if (state.failure != null) {
              return PernitErrorView(
                message: FailureMessageLocalizer.messageForFailure(
                  l10n,
                  state.failure!,
                ),
                actionLabel: l10n.failureRetry,
                onRetry: () =>
                    context.read<SalesInvoiceDetailCubit>().load(invoiceId),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<SalesInvoiceDetailCubit>().load(invoiceId),
            child: _InvoiceDetailsBody(
              invoice: invoice,
              isWorking: state.isWorking,
              isPricing: state.action == SalesInvoiceDetailAction.pricing,
              isPosting: state.action == SalesInvoiceDetailAction.posting,
              canPrice: _hasPermission(Permissions.changeSalesInvoice),
              canPost: _hasPermission(Permissions.postSalesInvoice),
              onCollect:
                  invoice.status == 'posted' &&
                      _hasPermission(Permissions.addPayment) &&
                      ErpDecimal.tryParse(
                            invoice.outstandingAmount ?? '',
                          )?.isPositive ==
                          true
                  ? () => _collect(context, invoice)
                  : null,
              onPrice: (pricing) async {
                final success = await context
                    .read<SalesInvoiceDetailCubit>()
                    .price(invoiceId, pricing);
                if (success && context.mounted) {
                  PernitFeedback.success(context, l10n.salesInvoicePriceSaved);
                }
              },
              onPost: () async {
                final confirmed = await showPernitConfirmationDialog(
                  context: context,
                  title: l10n.commonConfirm,
                  message: l10n.salesInvoicePostConfirm,
                  confirmLabel: l10n.salesInvoicePost,
                  cancelLabel: l10n.commonCancel,
                );
                if (!confirmed || !context.mounted) return;
                final success = await context
                    .read<SalesInvoiceDetailCubit>()
                    .post(invoiceId);
                if (success && context.mounted) {
                  PernitFeedback.success(context, l10n.salesInvoicePosted);
                }
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _collect(BuildContext context, SalesInvoice invoice) async {
    final payment = await Navigator.of(context).push<Payment>(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => sl<PaymentCubit>(),
          child: PaymentFormScreen(
            invoiceId: invoice.id,
            invoiceNo: invoice.invoiceNo,
            currencyCode: invoice.currencyCode,
            outstandingAmount: invoice.outstandingAmount,
            canPost: _hasPermission(Permissions.postPayment),
          ),
        ),
      ),
    );
    if (!context.mounted) return;
    await context.read<SalesInvoiceDetailCubit>().load(invoice.id);
    if (payment?.status == PaymentStatus.posted && context.mounted) {
      PernitFeedback.success(
        context,
        AppLocalizations.of(context)!.paymentPosted,
      );
    }
  }

  bool _hasPermission(String permission) {
    final state = sl<AuthSessionCubit>().state;
    return state is AuthSessionAuthenticated &&
        state.session.user.hasPermission(permission);
  }
}

class _InvoiceDetailsBody extends StatelessWidget {
  final SalesInvoice invoice;
  final bool isWorking;
  final bool isPricing;
  final bool isPosting;
  final bool canPrice;
  final bool canPost;
  final ValueChanged<SalesInvoicePricing> onPrice;
  final VoidCallback onPost;
  final VoidCallback? onCollect;

  const _InvoiceDetailsBody({
    required this.invoice,
    required this.isWorking,
    required this.isPricing,
    required this.isPosting,
    required this.canPrice,
    required this.canPost,
    required this.onPrice,
    required this.onPost,
    this.onCollect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDraft = invoice.status == 'draft';
    final canPostCurrentInvoice =
        invoice.isExternal ||
        invoice.lines.isNotEmpty &&
            invoice.lines.every((line) => line.unitPrice != null);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(16.r),
      children: [
        _InvoiceHeader(invoice: invoice),
        if (invoice.status == 'posted') ...[
          SizedBox(height: 8.h),
          SalesInvoicePdfButton(invoice: invoice),
        ],
        SizedBox(height: 12.h),
        Text(
          l10n.salesInvoiceLines,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: PernitFontWeights.bold),
        ),
        SizedBox(height: 8.h),
        if (invoice.isExternal)
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Text(invoice.notes ?? l10n.externalInvoiceLabel),
            ),
          )
        else if (invoice.lines.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Text(l10n.salesInvoiceNoLines),
            ),
          )
        else
          for (final line in invoice.lines) ...[
            _InvoiceLineCard(line: line, currencyCode: invoice.currencyCode),
            SizedBox(height: 8.h),
          ],
        SizedBox(height: 4.h),
        _InvoiceTotals(invoice: invoice),
        if (onCollect != null) ...[
          SizedBox(height: 8.h),
          PernitButton(
            label: l10n.paymentCollect,
            icon: Icons.payments_outlined,
            onPressed: isWorking ? null : onCollect,
          ),
        ],
        if (isDraft && canPrice && !invoice.isExternal) ...[
          SizedBox(height: 12.h),
          _SalesInvoicePricingForm(
            invoice: invoice,
            isBusy: isWorking,
            isWorking: isPricing,
            onSubmit: onPrice,
          ),
        ],
        if (isDraft && canPost && canPostCurrentInvoice) ...[
          SizedBox(height: 12.h),
          PernitButton(
            label: l10n.salesInvoicePost,
            icon: Icons.check_circle_outline,
            isLoading: isPosting,
            onPressed: isWorking ? null : onPost,
          ),
        ],
      ],
    );
  }
}

class _InvoiceHeader extends StatelessWidget {
  final SalesInvoice invoice;

  const _InvoiceHeader({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    invoice.invoiceNo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: PernitFontWeights.bold,
                    ),
                  ),
                ),
                PernitStatusBadge(
                  label: _statusLabel(l10n, invoice.status),
                  tone: invoice.status == 'posted'
                      ? PernitStatusBadgeTone.success
                      : PernitStatusBadgeTone.pending,
                ),
              ],
            ),
            if (invoice.productNames.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                l10n.invoiceProducts(invoice.productNames.join('، ')),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: PernitColors.primaryDark,
                ),
              ),
            ],
            SizedBox(height: 12.h),
            _InvoiceFact(
              label: l10n.salesInvoiceCustomer,
              value: invoice.customerName,
            ),
            if (invoice.invoiceDate != null)
              _InvoiceFact(
                label: l10n.salesInvoiceDate,
                value:
                    '${invoice.invoiceDate!.day}/${invoice.invoiceDate!.month}/'
                    '${invoice.invoiceDate!.year}',
              ),
            if (invoice.sourceType != null)
              _InvoiceFact(
                label: l10n.salesInvoiceSource,
                value: invoice.isExternal
                    ? l10n.externalInvoiceLabel
                    : invoice.sourceType == 'raw_material_sale'
                    ? l10n.saleInvoiceBulkSource
                    : invoice.sourceType == 'finished_goods_loading'
                    ? l10n.saleInvoiceFinishedSource
                    : invoice.sourceType!,
              ),
            if (invoice.externalReference case final reference?)
              _InvoiceFact(
                label: l10n.sourceInvoiceReference,
                value: reference,
              ),
            if (invoice.currencyCode != 'EGP' && invoice.exchangeRate != null)
              _InvoiceFact(
                label: l10n.salesInvoiceExchangeRate,
                value: '${invoice.exchangeRate} EGP',
              ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) {
    return switch (status) {
      'posted' => l10n.invoiceStatusPosted,
      'cancelled' => l10n.invoiceStatusCancelled,
      _ => l10n.invoiceStatusDraft,
    };
  }
}

class _InvoiceLineCard extends StatelessWidget {
  final SalesInvoiceLine line;
  final String currencyCode;

  const _InvoiceLineCard({required this.line, required this.currencyCode});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              line.description,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: PernitFontWeights.bold,
              ),
            ),
            SizedBox(height: 8.h),
            _InvoiceFact(
              label: l10n.salesInvoiceQuantityTons,
              value: displayCompactDecimal(line.quantityTons),
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceUnitPrice,
              value: line.unitPrice == null
                  ? l10n.salesInvoiceNotPriced
                  : '${displayCompactDecimal(line.unitPrice!)} $currencyCode',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceLineNet,
              value: '${displayCompactDecimal(line.netAmount)} $currencyCode',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceLineDiscount,
              value:
                  '${displayCompactDecimal(line.discountAmount)} $currencyCode',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceLineTax,
              value: '${displayCompactDecimal(line.taxAmount)} $currencyCode',
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceTotals extends StatelessWidget {
  final SalesInvoice invoice;

  const _InvoiceTotals({required this.invoice});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.salesInvoiceTotals,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: PernitFontWeights.bold,
              ),
            ),
            SizedBox(height: 8.h),
            _InvoiceFact(
              label: l10n.salesInvoiceSubtotal,
              value:
                  '${displayCompactDecimal(invoice.totalAmount)} ${invoice.currencyCode}',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceDiscount,
              value:
                  '${displayCompactDecimal(invoice.discountAmount)} ${invoice.currencyCode} '
                  '(${displayCompactDecimal(invoice.discountPercentage)}%)',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceTax,
              value:
                  '${displayCompactDecimal(invoice.taxAmount)} ${invoice.currencyCode} '
                  '(${displayCompactDecimal(invoice.taxPercentage)}%)',
            ),
            _InvoiceFact(
              label: l10n.salesInvoiceNet,
              value:
                  '${displayCompactDecimal(invoice.netAmount)} ${invoice.currencyCode}',
            ),
            if (invoice.status == 'posted') ...[
              if (invoice.paidAmount case final paid?)
                _InvoiceFact(
                  label: l10n.salesInvoicePaid,
                  value:
                      '${displayCompactDecimal(paid)} ${invoice.currencyCode}',
                ),
              if (invoice.creditedAmount case final credit?)
                _InvoiceFact(
                  label: l10n.salesInvoiceCredits,
                  value:
                      '${displayCompactDecimal(credit)} ${invoice.currencyCode}',
                ),
              if (invoice.outstandingAmount case final outstanding?)
                _InvoiceFact(
                  label: l10n.salesInvoiceOutstanding,
                  value:
                      '${displayCompactDecimal(outstanding)} ${invoice.currencyCode}',
                ),
            ],
            if (invoice.currencyCode != 'EGP') ...[
              _InvoiceFact(
                label: l10n.salesInvoiceSubtotalEgp,
                value: '${displayCompactDecimal(invoice.baseTotalAmount)} EGP',
              ),
              _InvoiceFact(
                label: l10n.salesInvoiceDiscountEgp,
                value:
                    '${displayCompactDecimal(invoice.baseDiscountAmount)} EGP',
              ),
              _InvoiceFact(
                label: l10n.salesInvoiceTaxEgp,
                value: '${displayCompactDecimal(invoice.baseTaxAmount)} EGP',
              ),
              _InvoiceFact(
                label: l10n.salesInvoiceBaseNet,
                value: '${displayCompactDecimal(invoice.baseNetAmount)} EGP',
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvoiceFact extends StatelessWidget {
  final String label;
  final String value;

  const _InvoiceFact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color:
                      label ==
                              AppLocalizations.of(
                                context,
                              )!.salesInvoiceOutstanding ||
                          label == AppLocalizations.of(context)!.salesInvoiceNet
                      ? PernitColors.primary
                      : PernitColors.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesInvoicePricingForm extends StatefulWidget {
  final SalesInvoice invoice;
  final bool isWorking;
  final bool isBusy;
  final ValueChanged<SalesInvoicePricing> onSubmit;

  const _SalesInvoicePricingForm({
    required this.invoice,
    required this.isWorking,
    required this.isBusy,
    required this.onSubmit,
  });

  @override
  State<_SalesInvoicePricingForm> createState() =>
      _SalesInvoicePricingFormState();
}

class _SalesInvoicePricingFormState extends State<_SalesInvoicePricingForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _currencyController;
  late final TextEditingController _exchangeRateController;
  late final TextEditingController _discountController;
  late final TextEditingController _taxController;
  late Map<int, TextEditingController> _linePriceControllers;

  @override
  void initState() {
    super.initState();
    _currencyController = TextEditingController(
      text: widget.invoice.currencyCode,
    );
    _exchangeRateController = TextEditingController(
      text: widget.invoice.exchangeRate ?? '',
    );
    _discountController = TextEditingController(
      text: widget.invoice.discountPercentage,
    );
    _taxController = TextEditingController(text: widget.invoice.taxPercentage);
    _linePriceControllers = _createLineControllers(widget.invoice);
  }

  @override
  void didUpdateWidget(covariant _SalesInvoicePricingForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.invoice != widget.invoice) {
      _currencyController.text = widget.invoice.currencyCode;
      _exchangeRateController.text = widget.invoice.exchangeRate ?? '';
      _discountController.text = widget.invoice.discountPercentage;
      _taxController.text = widget.invoice.taxPercentage;
      for (final controller in _linePriceControllers.values) {
        controller.dispose();
      }
      _linePriceControllers = _createLineControllers(widget.invoice);
    }
  }

  @override
  void dispose() {
    _currencyController.dispose();
    _exchangeRateController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    for (final controller in _linePriceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.salesInvoicePricing,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: PernitFontWeights.bold,
                ),
              ),
              SizedBox(height: 10.h),
              TextFormField(
                controller: _currencyController,
                enabled: !widget.isBusy,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.salesInvoiceCurrency,
                  prefixIcon: const Icon(Icons.currency_exchange_outlined),
                ),
                validator: (value) {
                  final code = value?.trim().toUpperCase() ?? '';
                  return RegExp(r'^[A-Z]{3}$').hasMatch(code)
                      ? null
                      : l10n.salesInvoiceCurrencyInvalid;
                },
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: _exchangeRateController,
                enabled: !widget.isBusy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.salesInvoiceExchangeRate,
                  prefixIcon: const Icon(Icons.price_change_outlined),
                ),
                validator: (value) {
                  if (_currencyController.text.trim().toUpperCase() == 'EGP') {
                    return null;
                  }
                  final rate = ErpDecimal.tryParse(value ?? '');
                  return rate?.isPositive == true
                      ? null
                      : l10n.salesInvoiceExchangeRateInvalid;
                },
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: _discountController,
                enabled: !widget.isBusy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.salesInvoiceDiscountPercentage,
                  prefixIcon: const Icon(Icons.discount_outlined),
                ),
                validator: (value) => _nonNegativeValidator(
                  value,
                  l10n.salesInvoiceNumberInvalid,
                ),
              ),
              SizedBox(height: 8.h),
              TextFormField(
                controller: _taxController,
                enabled: !widget.isBusy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.salesInvoiceTaxPercentage,
                  prefixIcon: const Icon(Icons.percent_outlined),
                ),
                validator: (value) => _nonNegativeValidator(
                  value,
                  l10n.salesInvoiceNumberInvalid,
                ),
              ),
              for (final line in widget.invoice.lines) ...[
                SizedBox(height: 8.h),
                TextFormField(
                  controller: _linePriceControllers[line.id],
                  enabled: !widget.isBusy,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.salesInvoicePriceForLine(
                      line.lineNumber,
                      line.description,
                    ),
                    prefixIcon: const Icon(Icons.sell_outlined),
                  ),
                  validator: (value) => _nonNegativeValidator(
                    value,
                    l10n.salesInvoiceLinePriceRequired,
                  ),
                ),
              ],
              SizedBox(height: 14.h),
              PernitButton(
                label: l10n.salesInvoiceSavePrices,
                icon: Icons.save_outlined,
                isLoading: widget.isWorking,
                onPressed: widget.isBusy ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<int, TextEditingController> _createLineControllers(SalesInvoice invoice) {
    return {
      for (final line in invoice.lines)
        line.id: TextEditingController(text: line.unitPrice ?? ''),
    };
  }

  String? _nonNegativeValidator(String? value, String error) {
    final decimal = ErpDecimal.tryParse(value ?? '');
    return decimal != null && !decimal.isNegative ? null : error;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final currencyCode = _currencyController.text.trim().toUpperCase();
    final exchangeRate = currencyCode == 'EGP'
        ? null
        : ErpDecimal.parse(_exchangeRateController.text).toJson();
    widget.onSubmit(
      SalesInvoicePricing(
        currencyCode: currencyCode,
        exchangeRate: exchangeRate,
        discountPercentage: ErpDecimal.parse(_discountController.text).toJson(),
        taxPercentage: ErpDecimal.parse(_taxController.text).toJson(),
        linePrices: [
          for (final line in widget.invoice.lines)
            SalesInvoiceLinePrice(
              lineId: line.id,
              unitPrice: ErpDecimal.parse(
                _linePriceControllers[line.id]!.text,
              ).toJson(),
            ),
        ],
      ),
    );
  }
}
