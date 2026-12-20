import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/helpers/display_decimal.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment_cubit.dart';

/// فتح نموذج دفعة مرتبط بفاتورة (تحصيل من عميل أو دفع لمورّد).
Future<Payment?> openInvoicePayment(
  BuildContext context, {
  required int invoiceId,
  required String invoiceNo,
  required String invoiceType,
  String? partyName,
  String? currencyCode,
  String? outstandingAmount,
  required bool canPost,
}) {
  return Navigator.of(context).push<Payment>(
    MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => sl<PaymentCubit>(),
        child: PaymentFormScreen(
          invoiceId: invoiceId,
          invoiceNo: invoiceNo,
          invoiceType: invoiceType,
          partyName: partyName,
          currencyCode: currencyCode,
          outstandingAmount: outstandingAmount,
          canPost: canPost,
        ),
      ),
    ),
  );
}

class PaymentFormScreen extends StatefulWidget {
  final int? invoiceId;
  final String? invoiceNo;

  /// `sales` لتحصيل من عميل، و`purchase` لدفع لمورّد.
  final String? invoiceType;
  final String? partyName;
  final String? currencyCode;
  final String? outstandingAmount;
  final bool canPost;

  const PaymentFormScreen({
    super.key,
    this.invoiceId,
    this.invoiceNo,
    this.invoiceType,
    this.partyName,
    this.currencyCode,
    this.outstandingAmount,
    this.canPost = false,
  });

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _paymentNoController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  PaymentType _paymentType = PaymentType.outgoing;
  PaymentMethod? _paymentMethod;
  Payment? _saved;
  bool _working = false;

  bool get _isPurchaseInvoice => widget.invoiceType == 'purchase';

  @override
  void initState() {
    super.initState();
    if (widget.invoiceId != null) {
      // تحصيل من عميل (مبيعات) وارد، ودفع لمورّد (مشتريات) صادر.
      _paymentType = _isPurchaseInvoice
          ? PaymentType.outgoing
          : PaymentType.incoming;
      _amountController.text = widget.outstandingAmount ?? '';
    }
  }

  @override
  void dispose() {
    _paymentNoController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_working || _saved != null || !_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _working = true);
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PaymentCubit>();
    final result = await cubit.create(
      PaymentDraft(
        paymentNo: _paymentNoController.text.trim(),
        paymentType: _paymentType,
        invoiceType:
            widget.invoiceType ??
            (_paymentType == PaymentType.incoming ? 'sales' : 'purchase'),
        invoiceId: widget.invoiceId,
        amount: ErpDecimal.parse(_amountController.text).toJson(),
        paymentDate: DateTime.now(),
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _working = false);
    switch (result) {
      case ApiFailure(:final failure):
        PernitFeedback.error(
          context,
          FailureMessageLocalizer.messageForFailure(l10n, failure),
        );
      case ApiSuccess(:final data):
        if (!widget.canPost) {
          Navigator.of(context).pop(data);
        } else {
          setState(() => _saved = data);
          PernitFeedback.success(context, l10n.paymentDraftSaved);
        }
    }
  }

  Future<void> _post(Payment payment) async {
    if (_working) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.paymentPost,
      message: l10n.paymentPostConfirm,
      confirmLabel: l10n.paymentPost,
      cancelLabel: l10n.commonCancel,
    );
    if (!mounted || !confirmed || _working) return;
    setState(() => _working = true);
    final result = await context.read<PaymentCubit>().post(payment.id);
    if (!mounted) return;
    setState(() => _working = false);
    switch (result) {
      case ApiFailure(:final failure):
        PernitFeedback.error(
          context,
          FailureMessageLocalizer.messageForFailure(l10n, failure),
        );
      case ApiSuccess(:final data):
        Navigator.of(context).pop(data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = _saved;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.invoiceId == null
              ? l10n.paymentCreate
              : _isPurchaseInvoice
              ? l10n.paymentPaySupplier
              : l10n.paymentCollect,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.invoiceNo case final invoiceNo?)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const PernitIconDisc(Icons.receipt_long_rounded),
                  title: Text(invoiceNo, textDirection: TextDirection.ltr),
                  subtitle: Text(
                    [
                      if (widget.partyName?.trim().isNotEmpty ?? false)
                        widget.partyName!.trim(),
                      '${l10n.salesInvoiceOutstanding}  ${displayDecimal(widget.outstandingAmount ?? '')} ${widget.currencyCode ?? ''}',
                    ].join('\n'),
                  ),
                ),
              if (draft != null) ...[
                Text(l10n.paymentDraftSaved),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const PernitIconDisc(Icons.payments_outlined),
                  title: Text(draft.paymentNo),
                  subtitle: Text(
                    '${draft.amount} ${widget.currencyCode ?? ''}',
                  ),
                ),
                PernitButton(
                  onPressed: _working ? null : () => _post(draft),
                  label: l10n.paymentPost,
                ),
              ] else ...[
                TextFormField(
                  controller: _paymentNoController,
                  decoration: InputDecoration(
                    labelText: l10n.paymentNo,
                    prefixIcon: const Icon(Icons.tag_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.commonFieldRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: l10n.paymentAmount,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) =>
                      ErpDecimal.tryParse(v ?? '')?.isPositive == true
                      ? null
                      : l10n.paymentPositiveAmount,
                ),
                const SizedBox(height: 12),
                if (widget.invoiceId == null)
                  DropdownButtonFormField<PaymentType>(
                    initialValue: _paymentType,
                    decoration: InputDecoration(labelText: l10n.paymentType),
                    items: PaymentType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t == PaymentType.incoming
                                  ? l10n.paymentIncoming
                                  : l10n.paymentOutgoing,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _paymentType = v!),
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PaymentMethod?>(
                  initialValue: _paymentMethod,
                  decoration: InputDecoration(
                    labelText: l10n.paymentMethod,
                    prefixIcon: const Icon(Icons.account_balance_outlined),
                  ),
                  items: [null, ...PaymentMethod.values]
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(switch (m) {
                            PaymentMethod.cash => l10n.paymentCash,
                            PaymentMethod.bank => l10n.paymentBank,
                            PaymentMethod.cheque => l10n.paymentCheque,
                            null => '',
                          }),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _paymentMethod = v),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.productionReason,
                    prefixIcon: const Icon(Icons.notes_rounded),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                PernitButton(
                  onPressed: _working ? null : _submit,
                  label: l10n.paymentSaveDraft,
                  icon: Icons.save_outlined,
                ),
              ],
              if (_working) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
