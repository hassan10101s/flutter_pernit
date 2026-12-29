import '../../../../core/localization/failure_message_localizer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/order_lookup.dart';
import '../../domain/entities/purchase_order.dart';
import '../../domain/entities/purchase_order_draft.dart';
import '../bloc/purchase_form_cubit.dart';
import '../bloc/order_form_state.dart';
import '../widgets/helpers.dart';

class PurchaseFormScreen extends StatelessWidget {
  final int? orderId;

  const PurchaseFormScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<PurchaseFormCubit>();
        final id = orderId;
        if (id != null) {
          cubit.load(id);
        }
        return cubit;
      },
      child: _PurchaseFormView(orderId: orderId),
    );
  }
}

class _PurchaseFormView extends StatefulWidget {
  final int? orderId;

  const _PurchaseFormView({required this.orderId});

  @override
  State<_PurchaseFormView> createState() => _PurchaseFormViewState();
}

class _PurchaseFormViewState extends State<_PurchaseFormView> {
  final _expectedDateController = TextEditingController();
  final _notesController = TextEditingController();
  OrderLookup? _supplier;
  String _status = 'draft';
  bool _initialized = false;

  @override
  void dispose() {
    _expectedDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initialize(PurchaseOrder? order) {
    if (_initialized || order == null) {
      return;
    }
    _initialized = true;
    _supplier = OrderLookup(id: order.supplierId, label: order.supplierName);
    _status = order.status;
    _expectedDateController.text = dateText(order.expectedDate);
    _notesController.text = order.notes ?? '';
  }

  Failure? _lastFailure;

  String? _fieldError(Failure? failure, String field) {
    return FailureMessageLocalizer.messageForField(
      AppLocalizations.of(context)!,
      failure,
      field,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<PurchaseFormCubit, OrderFormState<PurchaseOrder>>(
      listener: (context, state) {
        if (state is OrderFormSuccess<PurchaseOrder>) {
          Navigator.of(context).pop(true);
        } else if (state.failure != null) {
          _lastFailure = state.failure;
        }
      },
      builder: (context, state) {
        final failure = state.failure ?? _lastFailure;
        final current = state.item;
        _initialize(current);
        final isSubmitting = state is OrderFormSubmitting<PurchaseOrder>;
        final isInitialEditLoad =
            widget.orderId != null &&
            state is OrderFormLoading<PurchaseOrder> &&
            current == null;
        if (isInitialEditLoad) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.orderId == null
                  ? l10n.purchaseOrderCreate
                  : l10n.purchaseOrderEdit,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitLookupAutocompleteField<int>(
                  key: ValueKey(_supplier?.id),
                  fetchItems: (query) async {
                    final items = await context
                        .read<PurchaseFormCubit>()
                        .searchSuppliers(query);
                    return items.map(lookupItem).toList(growable: false);
                  },
                  selectedItem: _supplier == null
                      ? null
                      : lookupItem(_supplier!),
                  onSelected: (item) {
                    setState(() {
                      _supplier = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _supplier = null),
                  labelText: l10n.purchaseOrderSupplier,
                  hintText: l10n.purchaseOrderSupplierHint,
                  emptyText: l10n.commonNoResults,
                  errorText: _fieldError(failure, 'supplier') ?? '',
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderStatus,
                    helperMaxLines: 2,
                    helperText: _status != 'draft'
                        ? null
                        : Localizations.localeOf(context).languageCode == 'ar'
                        ? 'المسودة لن تظهر في تسجيل الدخول حتى اعتماد أمر الشراء.'
                        : 'Draft orders appear at the gate after approval.',
                    errorText: _fieldError(failure, 'status'),
                  ),
                  items: [
                    for (final status in const [
                      'draft',
                      'ordered',
                      'received',
                      'cancelled',
                    ])
                      DropdownMenuItem(
                        value: status,
                        child: Text(purchaseStatusLabel(l10n, status)),
                      ),
                  ],
                  onChanged: current?.isClosed == true || isSubmitting
                      ? null
                      : (value) {
                          if (value != null) setState(() => _status = value);
                        },
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _expectedDateController,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderExpectedDate,
                    hintText: l10n.purchaseOrderExpectedDateHint,
                    errorText: _fieldError(failure, 'expected_date'),
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.purchaseOrderNotes,
                    hintText: l10n.purchaseOrderNotesHint,
                    errorText: _fieldError(failure, 'notes'),
                  ),
                  minLines: 3,
                  maxLines: 5,
                ),
                if (failure != null &&
                    (failure.nonFieldErrors.isNotEmpty ||
                        failure.fieldErrors.isNotEmpty)) ...[
                  SizedBox(height: 8.h),
                  ...FailureMessageLocalizer.messageForFailure(l10n, failure)
                      .split("\n")
                      .map(
                        (e) => Padding(
                          padding: EdgeInsets.only(bottom: 4.h),
                          child: Text(
                            e,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ),
                      ),
                ],
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.purchaseOrderSave,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting || current?.isClosed == true
                      ? null
                      : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final supplier = _supplier;
    if (supplier == null) {
      showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    context.read<PurchaseFormCubit>().submit(
      id: widget.orderId,
      draft: PurchaseOrderDraft(
        supplierId: supplier.id,
        status: _status,
        expectedDate: readDate(_expectedDateController.text),
        notes: _notesController.text,
      ),
    );
  }
}
