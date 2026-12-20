import '../../../../core/localization/failure_message_localizer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/order_lookup.dart';
import '../../domain/entities/sales_order.dart';
import '../../domain/entities/sales_order_draft.dart';
import '../bloc/sales_form_cubit.dart';
import '../bloc/order_form_state.dart';
import '../widgets/helpers.dart';

class SalesFormScreen extends StatelessWidget {
  final int? orderId;

  const SalesFormScreen({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<SalesFormCubit>();
        final id = orderId;
        if (id != null) {
          cubit.load(id);
        }
        return cubit;
      },
      child: _SalesFormView(orderId: orderId),
    );
  }
}

class _SalesFormView extends StatefulWidget {
  final int? orderId;

  const _SalesFormView({required this.orderId});

  @override
  State<_SalesFormView> createState() => _SalesFormViewState();
}

class _SalesFormViewState extends State<_SalesFormView> {
  static const _statuses = [
    'draft',
    'confirmed',
    'loading',
    'completed',
    'partial',
    'cancelled',
  ];

  final _orderNoController = TextEditingController();
  final _deliveryDateController = TextEditingController();
  final _totalOrderedController = TextEditingController();
  final _totalLoadedController = TextEditingController();
  final _notesController = TextEditingController();
  OrderLookup? _customer;
  OrderLookup? _warehouse;
  String _status = 'draft';
  bool _initialized = false;

  @override
  void dispose() {
    _orderNoController.dispose();
    _deliveryDateController.dispose();
    _totalOrderedController.dispose();
    _totalLoadedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initialize(SalesOrder? order) {
    if (_initialized || order == null) {
      return;
    }
    _initialized = true;
    _orderNoController.text = order.orderNo;
    _deliveryDateController.text = dateText(order.deliveryDate);
    _totalOrderedController.text = order.totalOrdered ?? '';
    _totalLoadedController.text = order.totalLoaded ?? '';
    _notesController.text = order.notes ?? '';
    _status = order.status;
    _customer = OrderLookup(id: order.customerId, label: order.customerName);
    _warehouse = OrderLookup(
      id: order.warehouseSourceId,
      label: order.warehouseSourceName ?? order.warehouseSourceId.toString(),
    );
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
    return BlocConsumer<SalesFormCubit, OrderFormState<SalesOrder>>(
      listener: (context, state) {
        if (state is OrderFormSuccess<SalesOrder>) {
          Navigator.of(context).pop(true);
        } else if (state.failure != null) {
          _lastFailure = state.failure;
        }
      },
      builder: (context, state) {
        final failure = state.failure ?? _lastFailure;
        _initialize(state.item);
        final isSubmitting = state is OrderFormSubmitting<SalesOrder>;
        final isInitialEditLoad =
            widget.orderId != null &&
            state is OrderFormLoading<SalesOrder> &&
            state.item == null;
        if (isInitialEditLoad) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.orderId == null
                  ? l10n.salesOrderCreate
                  : l10n.salesOrderEdit,
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _orderNoController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderOrderNo,
                    hintText: l10n.salesOrderOrderNoHint,
                    errorText: _fieldError(failure, 'order_no'),
                  ),
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: const ValueKey('sales-customer-lookup'),
                  fetchItems: (query) async {
                    final items = await context
                        .read<SalesFormCubit>()
                        .searchCustomers(query);
                    return items.map(lookupItem).toList(growable: false);
                  },
                  selectedItem: _customer == null
                      ? null
                      : lookupItem(_customer!),
                  onSelected: (item) {
                    setState(() {
                      _customer = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _customer = null),
                  labelText: l10n.salesOrderCustomer,
                  hintText: l10n.salesOrderCustomerHint,
                  emptyText: l10n.commonNoResults,
                  errorText: _fieldError(failure, 'customer') ?? '',
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                PernitLookupAutocompleteField<int>(
                  key: const ValueKey('sales-warehouse-lookup'),
                  fetchItems: (query) async {
                    final items = await context
                        .read<SalesFormCubit>()
                        .searchWarehouses(query);
                    return items.map(lookupItem).toList(growable: false);
                  },
                  selectedItem: _warehouse == null
                      ? null
                      : lookupItem(_warehouse!),
                  onSelected: (item) {
                    setState(() {
                      _warehouse = OrderLookup(
                        id: item.value,
                        label: item.label,
                      );
                    });
                  },
                  onCleared: () => setState(() => _warehouse = null),
                  labelText: l10n.salesOrderWarehouseSource,
                  hintText: l10n.salesOrderWarehouseSourceHint,
                  emptyText: l10n.commonNoResults,
                  errorText: _fieldError(failure, 'warehouse') ?? '',
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _statuses.contains(_status) ? _status : 'draft',
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderStatusTitle,
                    errorText: _fieldError(failure, 'status'),
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(value: status, child: Text(status)),
                  ],
                  onChanged: (value) =>
                      setState(() => _status = value ?? 'draft'),
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _deliveryDateController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderDeliveryDate,
                    hintText: l10n.salesOrderDeliveryDateHint,
                    errorText: _fieldError(failure, 'delivery_date'),
                  ),
                  keyboardType: TextInputType.datetime,
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _totalOrderedController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderTotalOrdered,
                    errorText: _fieldError(failure, 'total_ordered'),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _totalLoadedController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderTotalLoaded,
                    errorText: _fieldError(failure, 'total_loaded'),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,6}'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderNotes,
                    hintText: l10n.salesOrderNotesHint,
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
                  label: l10n.salesOrderSave,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final customer = _customer;
    final warehouse = _warehouse;
    if (customer == null ||
        warehouse == null ||
        _orderNoController.text.trim().isEmpty) {
      showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    context.read<SalesFormCubit>().submit(
      id: widget.orderId,
      draft: SalesOrderDraft(
        orderNo: _orderNoController.text,
        customerId: customer.id,
        warehouseSourceId: warehouse.id,
        status: _status,
        deliveryDate: readDate(_deliveryDateController.text),
        totalOrdered: _totalOrderedController.text,
        totalLoaded: _totalLoadedController.text,
        notes: _notesController.text,
      ),
    );
  }
}
