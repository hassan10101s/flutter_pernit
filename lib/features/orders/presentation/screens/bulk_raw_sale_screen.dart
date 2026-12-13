import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/permissions.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/routes.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../raw_material_entry/domain/entities/raw_material_entry_lookup.dart';
import '../../../raw_material_entry/domain/usecases/raw_material_workflow_use_cases.dart';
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
  final _picker = ImagePicker();
  PernitLookupItem<int>? _customer;
  PernitLookupItem<int>? _material;
  PernitLookupItem<int>? _warehouse;
  LookupOption? _silo;
  Future<ApiResult<List<LookupOption>>>? _silos;
  BulkSaleUnit _unit = BulkSaleUnit.ton;
  (String, Uint8List)? _photo;
  bool _checked = false;
  bool _picking = false;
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
                              BulkRawSaleEditing() =>
                                _picking ? null : () => _review(context),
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
              (item) => setState(() => _material = item),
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
                      labelText: l10n.rawInventoryActualWeight,
                    ),
                    validator: (value) =>
                        BulkRawSaleDraft.validQuantity(
                          _parseQuantity(value),
                          _unit,
                        )
                        ? null
                        : l10n.bulkRawSaleQuantityInvalid,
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
          space,
          _card(context, l10n.rawInventoryScaleImage, [
            if (_photo case (_, final bytes))
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  bytes,
                  height: 128,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Text(l10n.bulkRawSalePhotoError),
                ),
              ),
            if (_checked && _photo == null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.bulkRawSalePhotoRequired,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            PernitButton(
              label: _photo == null
                  ? l10n.bulkRawSalePhoto
                  : l10n.bulkRawSaleChangePhoto,
              variant: PernitButtonVariant.outlined,
              icon: Icons.add_a_photo_outlined,
              isLoading: _picking,
              onPressed: locked ? null : () => _choosePhoto(context),
            ),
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
    if (warehouse?.value == _warehouse?.value) return;
    setState(() {
      _warehouse = warehouse;
      _silo = null;
      _silos =
          warehouse != null &&
              hasPermission(Permissions.viewInventoryRawMaterial)
          ? sl<LoadRawMaterialStorageSilosUseCase>()(warehouse.value)
          : null;
    });
  }

  Widget _siloField(AppLocalizations l10n) {
    return FutureBuilder<ApiResult<List<LookupOption>>>(
      key: ValueKey(_warehouse!.value),
      future: _silos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        return switch (snapshot.data) {
          ApiSuccess(:final data) => DropdownButtonFormField<int>(
            initialValue: _silo?.id ?? 0,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.bulkRawSaleSilo),
            items: [
              DropdownMenuItem(
                value: 0,
                child: Text(l10n.bulkRawSaleWarehouseWide),
              ),
              for (final silo in data)
                DropdownMenuItem(
                  value: silo.id,
                  child: Text(silo.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (id) => setState(() {
              _silo = data.where((silo) => silo.id == id).firstOrNull;
            }),
          ),
          _ => TextButton.icon(
            onPressed: () => setState(
              () => _silos = sl<LoadRawMaterialStorageSilosUseCase>()(
                _warehouse!.value,
              ),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.bulkRawSaleSilosRetry),
          ),
        };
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
        value?.trim().isNotEmpty == true ? null : l10n.commonFieldRequired,
  );

  Future<void> _choosePhoto(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _picking = true);
    try {
      final camera = switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (camera)
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.rawInventoryTakePhoto),
                  onTap: () => Navigator.pop(sheet, ImageSource.camera),
                ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text(l10n.rawInventoryChoosePhoto),
                onTap: () => Navigator.pop(sheet, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
      if (source == null || !mounted) return;
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (file.name.trim().isEmpty || bytes.isEmpty) {
        if (context.mounted) {
          PernitFeedback.error(context, l10n.bulkRawSalePhotoError);
        }
        return;
      }
      setState(() => _photo = (file.name, bytes));
    } on Exception {
      if (context.mounted) {
        PernitFeedback.error(context, l10n.bulkRawSalePhotoError);
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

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
        _photo == null) {
      PernitFeedback.error(context, l10n.bulkRawSaleCheckFields);
      return;
    }
    final (name, bytes) = _photo!;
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
      imageName: name,
      image: bytes,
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
        const SizedBox(height: 12),
        _card(context, l10n.bulkRawSaleInvoice, [
          Text(l10n.bulkRawSaleInvoiceHint),
          if (hasPermission(Permissions.viewSalesInvoice)) ...[
            const SizedBox(height: 12),
            PernitButton(
              label: l10n.bulkRawSaleOpenInvoice,
              icon: Icons.receipt_long_outlined,
              onPressed: () => Navigator.pushNamed(
                context,
                Routes.salesInvoiceDetail,
                arguments: receipt.invoiceId,
              ),
            ),
          ],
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
        failure.nonFieldErrors.any(stockErrors.contains)) {
      return l10n.bulkRawSaleInsufficientStock;
    }
    final fieldLabels = {
      'customer': l10n.salesOrderCustomer,
      'raw_material': l10n.bulkRawSaleMaterial,
      'warehouse': l10n.salesOrderWarehouseSource,
      'storage_silo': l10n.bulkRawSaleSilo,
      'quantity': l10n.rawInventoryActualWeight,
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
