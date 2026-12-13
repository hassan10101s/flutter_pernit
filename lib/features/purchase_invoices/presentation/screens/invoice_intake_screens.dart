import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../orders/domain/usecases/search_customers_use_case.dart';
import '../../../orders/domain/usecases/search_suppliers_use_case.dart';
import '../../../orders/presentation/widgets/helpers.dart' show lookupItem;
import '../../domain/invoice_intake.dart';
import '../../domain/entities/purchase_invoice.dart';
import '../bloc/invoice_intake_cubit.dart';

class PendingPurchaseReceiptsScreen extends StatelessWidget {
  const PendingPurchaseReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => sl<InvoiceIntakeCubit>()..load(),
      child: BlocBuilder<InvoiceIntakeCubit, InvoiceIntakeState>(
        builder: (context, state) {
          final cubit = context.read<InvoiceIntakeCubit>();
          return Scaffold(
            appBar: AppBar(title: Text(l10n.pendingPurchaseReceipts)),
            body: RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.loading && state.rows.isEmpty)
                    const LinearProgressIndicator(),
                  if (state.failure case final failure?)
                    Text(
                      FailureMessageLocalizer.messageForFailure(l10n, failure),
                    ),
                  if (!state.loading &&
                      state.rows.isEmpty &&
                      state.failure == null)
                    Text(l10n.noPendingPurchaseReceipts),
                  for (final receipt in state.rows)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(receipt.supplier),
                        subtitle: Text(
                          '${receipt.number}\n${receipt.material} • ${_receiptQuantity(l10n, receipt)}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          final issued = await Navigator.of(context).push<bool>(
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: cubit,
                                child: _ConfirmPurchaseReceipt(receipt),
                              ),
                            ),
                          );
                          if (issued == true && context.mounted) {
                            PernitFeedback.success(
                              context,
                              l10n.salesInvoicePosted,
                            );
                            await cubit.load();
                          }
                        },
                      ),
                    ),
                  if (state.hasMore)
                    PernitButton(
                      label: l10n.rawWorkflowLoadMore,
                      isLoading: state.loading,
                      onPressed: () => cubit.load(more: true),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

String _unitLabel(AppLocalizations l10n, String unit) =>
    switch (unit.trim().toLowerCase()) {
      'ton' || 'tonne' || 't' || 'mt' => l10n.ton,
      'kg' => l10n.bulkRawSaleKg,
      _ => unit,
    };

String _receiptQuantity(AppLocalizations l10n, PendingPurchaseReceipt receipt) {
  final quantity =
      ErpDecimal.tryParse(receipt.quantity)?.value ?? receipt.quantity;
  return '$quantity ${_unitLabel(l10n, receipt.unit)}';
}

class _ConfirmPurchaseReceipt extends StatefulWidget {
  final PendingPurchaseReceipt receipt;
  const _ConfirmPurchaseReceipt(this.receipt);

  @override
  State<_ConfirmPurchaseReceipt> createState() =>
      _ConfirmPurchaseReceiptState();
}

class _ConfirmPurchaseReceiptState extends State<_ConfirmPurchaseReceipt> {
  final _form = GlobalKey<FormState>();
  final _reference = TextEditingController();
  late final _price = TextEditingController(text: widget.receipt.unitPrice);
  final _tax = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  bool _confirming = false;

  @override
  void dispose() {
    _reference.dispose();
    _price.dispose();
    _tax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final receipt = widget.receipt;
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<InvoiceIntakeCubit, InvoiceIntakeState>(
      builder: (context, state) => _IntakeScaffold(
        title: l10n.confirmPurchaseReceiptInvoice,
        saving: state.saving,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: ListTile(
                  title: Text(receipt.supplier),
                  subtitle: Text(
                    '${receipt.number}\n${receipt.material} • ${_receiptQuantity(l10n, receipt)}',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _requiredField(
                l10n,
                _reference,
                l10n.sourceInvoiceReference,
                100,
              ),
              _InvoiceDateField(
                date: _date,
                onChanged: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: 12),
              _numberField(
                l10n,
                _price,
                l10n.receiptInvoiceUnitPrice,
                allowZero: false,
              ),
              const SizedBox(height: 12),
              _numberField(
                l10n,
                _tax,
                l10n.salesInvoiceTaxPercentage,
                maximum: 100,
              ),
              const SizedBox(height: 16),
              PernitButton(
                label: l10n.confirmPurchaseReceiptInvoice,
                icon: Icons.check_circle_outline,
                isLoading: state.saving,
                onPressed: _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    if (_confirming || _form.currentState?.validate() != true) return;
    final l10n = AppLocalizations.of(context)!;
    final draft = ReceiptInvoiceConfirmation(
      widget.receipt.id,
      _reference.text.trim(),
      ErpDecimal.tryParseLocalized(_price.text)!,
      ErpDecimal.tryParseLocalized(_tax.text)!,
      _date,
    );
    _confirming = true;
    try {
      final approved = await showPernitConfirmationDialog(
        context: context,
        title: l10n.confirmPurchaseReceiptInvoice,
        message: l10n.confirmPurchaseReceiptInvoiceMessage,
        confirmLabel: l10n.salesInvoicePost,
        cancelLabel: l10n.commonCancel,
      );
      if (!approved || !mounted) return;
      final cubit = context.read<InvoiceIntakeCubit>();
      final id = await cubit.confirmReceipt(draft);
      if (!mounted) return;
      if (id != null) {
        Navigator.pop(context, true);
      } else {
        _showFailure(context, l10n, cubit);
      }
    } finally {
      _confirming = false;
    }
  }
}

class ExternalInvoiceFormScreen extends StatelessWidget {
  final ExternalInvoiceKind kind;
  const ExternalInvoiceFormScreen({super.key, required this.kind});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<InvoiceIntakeCubit>(),
    child: _ExternalInvoiceForm(kind),
  );
}

class PostExternalPurchaseScreen extends StatelessWidget {
  final PurchaseInvoice invoice;
  const PostExternalPurchaseScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<InvoiceIntakeCubit>(),
    child: _PostExternalPurchaseForm(invoice),
  );
}

class _PostExternalPurchaseForm extends StatefulWidget {
  final PurchaseInvoice invoice;
  const _PostExternalPurchaseForm(this.invoice);

  @override
  State<_PostExternalPurchaseForm> createState() =>
      _PostExternalPurchaseState();
}

class _PostExternalPurchaseState extends State<_PostExternalPurchaseForm> {
  ExternalPurchaseAccount? _account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final invoice = widget.invoice;
    final labels = {
      ExternalPurchaseAccount.operatingExpense: l10n.externalOperatingExpense,
      ExternalPurchaseAccount.rawMaterial: l10n.externalRawMaterialAccount,
      ExternalPurchaseAccount.finishedGoods: l10n.externalFinishedGoodsAccount,
      ExternalPurchaseAccount.costOfSales: l10n.externalCostOfSalesAccount,
    };
    return BlocBuilder<InvoiceIntakeCubit, InvoiceIntakeState>(
      builder: (context, state) => _IntakeScaffold(
        title: l10n.externalPurchasePost,
        saving: state.saving,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(invoice.externalReference ?? invoice.invoiceNo),
              subtitle: Text('${invoice.supplierName}\n${invoice.notes ?? ''}'),
              trailing: Text('${invoice.netAmount} EGP'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExternalPurchaseAccount>(
              isExpanded: true,
              initialValue: _account,
              decoration: InputDecoration(labelText: l10n.externalDebitAccount),
              items: [
                for (final entry in labels.entries)
                  DropdownMenuItem(value: entry.key, child: Text(entry.value)),
              ],
              onChanged: state.saving
                  ? null
                  : (value) => setState(() => _account = value),
            ),
            const SizedBox(height: 12),
            Text(l10n.externalPurchasePostNote),
            const SizedBox(height: 16),
            PernitButton(
              label: l10n.salesInvoicePost,
              icon: Icons.check_circle_outline,
              isLoading: state.saving,
              onPressed: _account == null
                  ? null
                  : () async {
                      final cubit = context.read<InvoiceIntakeCubit>();
                      final id = await cubit.postExternalPurchase(
                        invoice.id,
                        _account!,
                      );
                      if (!context.mounted) return;
                      if (id != null) {
                        Navigator.pop(context, true);
                      } else {
                        _showFailure(context, l10n, cubit);
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}

class _ExternalInvoiceForm extends StatefulWidget {
  final ExternalInvoiceKind kind;
  const _ExternalInvoiceForm(this.kind);

  @override
  State<_ExternalInvoiceForm> createState() => _ExternalInvoiceFormState();
}

class _ExternalInvoiceFormState extends State<_ExternalInvoiceForm> {
  final _form = GlobalKey<FormState>();
  final _reference = TextEditingController();
  final _description = TextEditingController();
  final _subtotal = TextEditingController();
  final _tax = TextEditingController(text: '0');
  DateTime _date = DateTime.now();
  PernitLookupItem<int>? _party;
  bool _checked = false;

  @override
  void dispose() {
    _reference.dispose();
    _description.dispose();
    _subtotal.dispose();
    _tax.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sales = widget.kind == ExternalInvoiceKind.sales;
    return BlocBuilder<InvoiceIntakeCubit, InvoiceIntakeState>(
      builder: (context, state) => _IntakeScaffold(
        title: sales ? l10n.externalSalesInvoice : l10n.externalPurchaseInvoice,
        saving: state.saving,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PernitLookupAutocompleteField<int>(
                fetchItems: (query) async {
                  final result = sales
                      ? await sl<SearchCustomersUseCase>()(search: query)
                      : await sl<SearchSuppliersUseCase>()(search: query);
                  return switch (result) {
                    ApiSuccess(:final data) =>
                      data.map(lookupItem).toList(growable: false),
                    ApiFailure(:final failure) => throw StateError(
                      FailureMessageLocalizer.messageForFailure(l10n, failure),
                    ),
                  };
                },
                selectedItem: _party,
                onSelected: (item) => setState(() => _party = item),
                onCleared: () => setState(() => _party = null),
                labelText: sales
                    ? l10n.salesOrderCustomer
                    : l10n.purchaseInvoiceSupplier,
                hintText: l10n.commonSearch,
                emptyText: l10n.commonNoResults,
                errorText: l10n.failureServer,
                loadingText: l10n.commonLoading,
                retryText: l10n.commonRetry,
              ),
              if (_checked && _party == null)
                Text(
                  l10n.commonFieldRequired,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 12),
              _requiredField(
                l10n,
                _reference,
                l10n.sourceInvoiceReference,
                100,
              ),
              const SizedBox(height: 12),
              _requiredField(
                l10n,
                _description,
                l10n.externalInvoiceDescription,
                255,
              ),
              const SizedBox(height: 12),
              _InvoiceDateField(
                date: _date,
                onChanged: (date) => setState(() => _date = date),
              ),
              const SizedBox(height: 8),
              _numberField(
                l10n,
                _subtotal,
                l10n.externalInvoiceSubtotal,
                allowZero: false,
              ),
              const SizedBox(height: 12),
              _numberField(l10n, _tax, l10n.externalInvoiceTax),
              const SizedBox(height: 18),
              PernitButton(
                label: l10n.externalInvoiceSaveDraft,
                icon: Icons.save_outlined,
                isLoading: state.saving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _checked = true);
    if (_form.currentState?.validate() != true || _party == null) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<InvoiceIntakeCubit>();
    final id = await cubit.addExternal(
      ExternalInvoiceDraft(
        kind: widget.kind,
        partyId: _party!.value,
        reference: _reference.text.trim(),
        description: _description.text.trim(),
        date: _date,
        subtotal: ErpDecimal.tryParseLocalized(_subtotal.text)!,
        tax: ErpDecimal.tryParseLocalized(_tax.text)!,
      ),
    );
    if (!mounted) return;
    if (id != null) {
      Navigator.pop(context, true);
    } else {
      _showFailure(context, l10n, cubit);
    }
  }
}

class _IntakeScaffold extends StatelessWidget {
  final String title;
  final bool saving;
  final Widget child;
  const _IntakeScaffold({
    required this.title,
    required this.saving,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [IgnorePointer(ignoring: saving, child: child)],
          ),
        ),
      ),
    ),
  );
}

class _InvoiceDateField extends StatelessWidget {
  final DateTime date;
  final ValueChanged<DateTime> onChanged;
  const _InvoiceDateField({required this.date, required this.onChanged});

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.calendar_today_outlined),
    title: Text(AppLocalizations.of(context)!.salesInvoiceDate),
    subtitle: Text(MaterialLocalizations.of(context).formatCompactDate(date)),
    onTap: () async {
      final selected = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (selected != null && context.mounted) onChanged(selected);
    },
  );
}

Widget _requiredField(
  AppLocalizations l10n,
  TextEditingController controller,
  String label,
  int maxLength,
) => TextFormField(
  controller: controller,
  maxLength: maxLength,
  decoration: InputDecoration(labelText: label, counterText: ''),
  validator: (value) =>
      value?.trim().isNotEmpty == true ? null : l10n.commonFieldRequired,
);

Widget _numberField(
  AppLocalizations l10n,
  TextEditingController controller,
  String label, {
  bool allowZero = true,
  int? maximum,
}) => TextFormField(
  controller: controller,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  decoration: InputDecoration(labelText: label),
  validator: (value) {
    final decimal = ErpDecimal.tryParseLocalized(value);
    if (decimal == null ||
        decimal.isNegative ||
        (!allowZero && decimal.isZero) ||
        (maximum != null &&
            decimal.compareTo(ErpDecimal.parse('$maximum')) > 0)) {
      return l10n.salesInvoiceNumberInvalid;
    }
    return null;
  },
);

void _showFailure(
  BuildContext context,
  AppLocalizations l10n,
  InvoiceIntakeCubit cubit,
) {
  if (cubit.state.failure case final failure?) {
    PernitFeedback.error(
      context,
      FailureMessageLocalizer.messageForFailure(l10n, failure),
    );
  }
}
