import '../../data/bulk_raw_sale_repository.dart';
import '../../../../core/helpers/display_decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/bulk_raw_sale.dart';
import '../../domain/entities/order_lookup.dart';
import '../../domain/usecases/search_customers_use_case.dart';
import '../../domain/usecases/search_raw_materials_use_case.dart';
import '../../domain/usecases/search_warehouses_use_case.dart';
import '../bloc/bulk_raw_sale_cubit.dart';
import '../widgets/helpers.dart';

class BulkRawSaleScreen extends StatelessWidget {
  const BulkRawSaleScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<BulkRawSaleCubit>(),
    child: const _SaleForm(),
  );
}

class _SaleForm extends StatefulWidget {
  const _SaleForm();

  @override
  State<_SaleForm> createState() => _SaleFormState();
}

class _SaleFormState extends State<_SaleForm> {
  final _form = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _vehicle = TextEditingController();
  final _driver = TextEditingController();
  final _reason = TextEditingController();
  PernitLookupItem<int>? _customer;
  PernitLookupItem<int>? _material;
  PernitLookupItem<int>? _warehouse;
  BulkStockSource? _silo;
  Future<List<BulkStockSource>>? _silos;
  BulkSaleUnit _unit = BulkSaleUnit.ton;
  bool _checked = false;
  bool _confirming = false;

  @override
  void dispose() {
    _quantity.dispose();
    _vehicle.dispose();
    _driver.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<BulkRawSaleCubit, BulkRawSaleState>(
      builder: (context, state) {
        final submitting = state is BulkRawSaleSubmitting;
        final locked = state is! BulkRawSaleEditing;
        final done = state is BulkRawSaleCompleted;
        return PopScope(
          canPop: !submitting,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.bulkRawSaleTitle)),
            body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: done
                    ? _receipt(context, state.receipt)
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (state case BulkRawSaleEditing(:final failure?))
                            _notice(context, _failureText(l10n, failure)),
                          if (state is BulkRawSalePending)
                            _notice(context, l10n.bulkRawSaleUncertain),
                          IgnorePointer(
                            ignoring: locked,
                            child: FocusScope(
                              canRequestFocus: !locked,
                              child: _fields(context, locked),
                            ),
                          ),
                          const SizedBox(height: 16),
                          PernitButton(
                            label: state is BulkRawSalePending
                                ? l10n.commonRetry
                                : l10n.bulkRawSaleSubmit,
                            icon: Icons.check_rounded,
                            isLoading: submitting,
                            onPressed: switch (state) {
                              BulkRawSalePending() =>
                                context.read<BulkRawSaleCubit>().retry,
                              BulkRawSaleEditing() => () => _review(context),
                              _ => null,
                            },
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _fields(BuildContext context, bool locked) {
    final l10n = AppLocalizations.of(context)!;
    const space = SizedBox(height: 12);
    return Form(
      key: _form,
      autovalidateMode: _checked
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(context, l10n.bulkRawSaleSource, [
            _lookup(
              l10n,
              l10n.salesOrderCustomer,
              _customer,
              (query) => sl<SearchCustomersUseCase>()(search: query),
              (item) => setState(() => _customer = item),
            ),
            space,
            _lookup(
              l10n,
              l10n.bulkRawSaleMaterial,
              _material,
              (query) => sl<SearchRawMaterialsUseCase>()(search: query),
              (item) => setState(() {
                _material = item;
                _reloadSources();
              }),
            ),
            space,
            _lookup(
              l10n,
              l10n.salesOrderWarehouseSource,
              _warehouse,
              (query) async =>
                  switch (await sl<SearchWarehousesUseCase>()(search: query)) {
                    ApiSuccess(:final data) => ApiSuccess(
                      data
                          .where(
                            (item) => const {
                              'raw_material',
                              'production_wip',
                              'quarantine',
                              'rework',
                            }.contains(item.metadata['warehouse_type']),
                          )
                          .toList(),
                    ),
                    final failure => failure,
                  },
              _selectWarehouse,
            ),
            if (_warehouse != null && _silos != null) ...[
              space,
              _siloField(l10n),
            ],
          ]),
          space,
          _card(context, l10n.bulkRawSaleLoad, [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantity,
                    enabled: !locked,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.salesOrderDetailQuantity,
                      errorMaxLines: 5,
                    ),
                    validator: (value) {
                      final quantity = _parseQuantity(value);
                      if (!BulkRawSaleDraft.validQuantity(quantity, _unit)) {
                        return l10n.bulkRawSaleQuantityInvalid;
                      }
                      if (_silo != null && !_silo!.covers(quantity!, _unit)) {
                        return l10n.bulkRawSaleInsufficientStock;
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 99,
                  child: DropdownButtonFormField<BulkSaleUnit>(
                    initialValue: _unit,
                    decoration: InputDecoration(labelText: l10n.productionUnit),
                    items: [
                      for (final unit in BulkSaleUnit.values)
                        DropdownMenuItem(
                          value: unit,
                          child: Text(_unitLabel(l10n, unit)),
                        ),
                    ],
                    onChanged: locked
                        ? null
                        : (unit) {
                            setState(() => _unit = unit!);
                            if (_checked) _form.currentState?.validate();
                          },
                  ),
                ),
              ],
            ),
            space,
            _text(
              l10n,
              _vehicle,
              l10n.bulkRawSaleVehicle,
              maxLength: 64,
              enabled: !locked,
            ),
            space,
            _text(
              l10n,
              _driver,
              l10n.bulkRawSaleDriver,
              maxLength: 128,
              enabled: !locked,
            ),
            space,
            _text(l10n, _reason, l10n.bulkRawSaleReason, enabled: !locked),
          ]),
        ],
      ),
    );
  }

  Widget _lookup(
    AppLocalizations l10n,
    String label,
    PernitLookupItem<int>? selected,
    Future<ApiResult<List<OrderLookup>>> Function(String) load,
    ValueChanged<PernitLookupItem<int>?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PernitLookupAutocompleteField<int>(
          fetchItems: (query) async => switch (await load(query)) {
            ApiSuccess(:final data) =>
              data.map(lookupItem).toList(growable: false),
            ApiFailure(:final failure) => throw StateError(
              FailureMessageLocalizer.messageForFailure(l10n, failure),
            ),
          },
          selectedItem: selected,
          onSelected: onChanged,
          onCleared: () => onChanged(null),
          labelText: label,
          hintText: l10n.commonSearch,
          emptyText: l10n.commonNoResults,
          errorText: l10n.failureServer,
          loadingText: l10n.commonLoading,
          retryText: l10n.commonRetry,
        ),
        if (_checked && selected == null)
          Text(
            l10n.commonFieldRequired,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }

  void _selectWarehouse(PernitLookupItem<int>? warehouse) {
    setState(() {
      _warehouse = warehouse;
      _reloadSources();
    });
  }

  void _reloadSources() {
    _silo = null;
    _silos = _warehouse == null || _material == null
        ? null
        : sl<BulkRawSaleRemoteDataSource>().sources(
            _material!.value,
            _warehouse!.value,
          );
  }

  Widget _siloField(AppLocalizations l10n) {
    return FutureBuilder<List<BulkStockSource>>(
      key: ObjectKey(_silos),
      future: _silos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        final data = snapshot.data ?? const <BulkStockSource>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data.isEmpty) ...[
              if (!snapshot.hasError) Text(l10n.bulkRawSaleInsufficientStock),
              PernitButton(
                variant: PernitButtonVariant.outlined,
                label: l10n.bulkRawSaleSilosRetry,
                icon: Icons.refresh_rounded,
                onPressed: () => setState(_reloadSources),
              ),
            ] else ...[
              DropdownButtonFormField<int>(
                initialValue: _silo?.id,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.bulkRawSaleSilo),
                validator: (id) =>
                    id == null ? l10n.rawReceivingStorageSiloHint : null,
                items: [
                  for (final silo in data)
                    DropdownMenuItem(
                      value: silo.id,
                      child: Text(
                        '${silo.label} • ${displayCompactDecimal(silo.availableKg.value)} ${l10n.bulkRawSaleKg}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) => setState(
                  () => _silo = data.where((s) => s.id == id).firstOrNull,
                ),
              ),
              if (_silo != null)
                Text(
                  '${l10n.prodAvailable}  ${displayCompactDecimal(_silo!.availableKg.value)} ${l10n.bulkRawSaleKg}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _text(
    AppLocalizations l10n,
    TextEditingController controller,
    String label, {
    int? maxLength,
    required bool enabled,
  }) => TextFormField(
    controller: controller,
    enabled: enabled,
    maxLength: maxLength,
    decoration: InputDecoration(labelText: label, counterText: ''),
    validator: (value) =>
        controller != _reason || value?.trim().isNotEmpty == true
        ? null
        : l10n.commonFieldRequired,
  );

  Future<void> _review(BuildContext context) async {
    if (_confirming) return;
    FocusScope.of(context).unfocus();
    setState(() => _checked = true);
    final valid = _form.currentState?.validate() == true;
    final l10n = AppLocalizations.of(context)!;
    if (!valid ||
        _customer == null ||
        _material == null ||
        _warehouse == null ||
        _silo == null) {
      PernitFeedback.error(context, l10n.bulkRawSaleCheckFields);
      return;
    }
    final draft = BulkRawSaleDraft(
      customerId: _customer!.value,
      materialId: _material!.value,
      warehouseId: _warehouse!.value,
      siloId: _silo?.id,
      quantity: _parseQuantity(_quantity.text)!,
      unit: _unit,
      vehicle: _vehicle.text.trim(),
      driver: _driver.text.trim(),
      reason: _reason.text.trim(),
    );
    _confirming = true;
    try {
      final confirmed = await showPernitConfirmationDialog(
        context: context,
        title: l10n.bulkRawSaleReview,
        message: [
          _customer!.label,
          '${_material!.label} • ${draft.quantity} ${_unitLabel(l10n, draft.unit)}',
          '${_warehouse!.label} • ${_silo?.label ?? l10n.bulkRawSaleWarehouseWide}',
          draft.vehicle,
          '',
          l10n.bulkRawSaleConfirm,
        ].join('\n'),
        confirmLabel: l10n.bulkRawSaleConfirmButton,
        cancelLabel: l10n.commonCancel,
      );
      if (confirmed && context.mounted) {
        await context.read<BulkRawSaleCubit>().submit(draft);
      }
    } finally {
      _confirming = false;
    }
  }

  Widget _receipt(BuildContext context, BulkRawSaleReceipt receipt) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _card(context, l10n.bulkRawSaleRecorded, [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PernitStatusBadge(
              label: l10n.bulkRawSaleCompleted,
              tone: PernitStatusBadgeTone.success,
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(
            receipt.number,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 8),
          Text(_customer!.label),
          Text(
            '${_material!.label} • ${_parseQuantity(_quantity.text)} ${_unitLabel(l10n, _unit)}',
          ),
          Text(
            '${_warehouse!.label} • ${_silo?.label ?? l10n.bulkRawSaleWarehouseWide}',
          ),
        ]),
      ],
    );
  }

  Widget _notice(BuildContext context, String message) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );

  Widget _card(BuildContext context, String title, List<Widget> children) =>
      Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      );

  String _failureText(AppLocalizations l10n, Failure failure) {
    const stockErrors = {
      'inventory.raw_material_sale_fifo_stock_insufficient',
      'production.insufficient_material',
    };
    if (stockErrors.contains(failure.serverCode) ||
        failure.nonFieldErrors.any(stockErrors.contains) ||
        failure.fieldErrors.values.expand((v) => v).any(stockErrors.contains)) {
      return l10n.bulkRawSaleInsufficientStock;
    }
    final fieldLabels = {
      'customer': l10n.salesOrderCustomer,
      'raw_material': l10n.bulkRawSaleMaterial,
      'warehouse': l10n.salesOrderWarehouseSource,
      'storage_silo': l10n.bulkRawSaleSilo,
      'quantity': l10n.salesOrderDetailQuantity,
      'unit': l10n.productionUnit,
      'vehicle_no': l10n.bulkRawSaleVehicle,
      'driver_name': l10n.bulkRawSaleDriver,
      'reason': l10n.bulkRawSaleReason,
      'weighbridge_image': l10n.rawInventoryScaleImage,
    };
    final fields = failure.fieldErrors.keys
        .map((key) => fieldLabels[key])
        .nonNulls
        .join('، ');
    return fields.isEmpty
        ? FailureMessageLocalizer.messageForFailure(l10n, failure)
        : '${l10n.bulkRawSaleCheckFields}\n$fields';
  }

  String _unitLabel(AppLocalizations l10n, BulkSaleUnit unit) =>
      unit == BulkSaleUnit.ton ? l10n.bulkRawSaleTon : l10n.bulkRawSaleKg;

  ErpDecimal? _parseQuantity(String? value) =>
      ErpDecimal.tryParseLocalized(value);
}
