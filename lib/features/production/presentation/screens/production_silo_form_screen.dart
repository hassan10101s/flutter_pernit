import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/production_lookup.dart';
import '../../domain/entities/production_silo.dart';
import '../bloc/production_silo_cubit.dart';

class ProductionSiloFormScreen extends StatefulWidget {
  final ProductionSilo? silo;

  const ProductionSiloFormScreen({super.key, this.silo});

  @override
  State<ProductionSiloFormScreen> createState() =>
      _ProductionSiloFormScreenState();
}

class _ProductionSiloFormScreenState extends State<ProductionSiloFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSubmitting = false;
  bool _shared = false;
  String _inputUnit = "ton";
  ErpDecimal? _capacityKg(String? value) => _inputUnit == "kg"
      ? ErpDecimal.tryParseLocalized(value)
      : ErpDecimal.tryParseLocalizedTonsAsKg(value);

  PernitLookupItem<int>? _selectedLine;
  PernitLookupItem<int>? _selectedWarehouse;

  @override
  void initState() {
    super.initState();
    if (widget.silo != null) {
      _codeController.text = widget.silo!.code;
      _shared = widget.silo!.isShared;
      _inputUnit = widget.silo!.inputUnit;
      if (widget.silo!.maxCapacityKg != null) {
        _capacityController.text =
            (widget.silo!.maxCapacityKg! / (_inputUnit == "ton" ? 1000 : 1))
                .toString();
      }
      _nameController.text = widget.silo!.name;
      _selectedLine = PernitLookupItem(
        value: widget.silo!.productionLine,
        label: '#${widget.silo!.productionLine}',
      );
      _selectedWarehouse = PernitLookupItem(
        value: widget.silo!.productionWipWarehouse,
        label: '#${widget.silo!.productionWipWarehouse}',
      );
      _resolveInitialNames();
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _capacityController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _resolveInitialNames() async {
    final cubit = context.read<ProductionSiloCubit>();
    final lines = await cubit.searchLines('');
    if (!mounted) return;
    final matchedLine = lines.cast<ProductionLookup?>().firstWhere(
      (l) => l!.id == widget.silo!.productionLine,
      orElse: () => null,
    );
    if (matchedLine != null) {
      setState(() {
        _selectedLine = PernitLookupItem(
          value: matchedLine.id,
          label: matchedLine.label,
          subtitle: matchedLine.subtitle,
        );
      });
    }
    final warehouses = await cubit.searchWipWarehouses('');
    if (!mounted) return;
    final matchedWarehouse = warehouses.cast<ProductionLookup?>().firstWhere(
      (w) => w!.id == widget.silo!.productionWipWarehouse,
      orElse: () => null,
    );
    if (matchedWarehouse != null) {
      setState(() {
        _selectedWarehouse = PernitLookupItem(
          value: matchedWarehouse.id,
          label: matchedWarehouse.label,
          subtitle: matchedWarehouse.subtitle,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLine == null || _selectedWarehouse == null) return;
    setState(() => _isSubmitting = true);
    final cubit = context.read<ProductionSiloCubit>();
    final draft = ProductionSiloDraft(
      code: _codeController.text.trim(),
      maxCapacityKg: double.tryParse(
        _capacityKg(_capacityController.text)?.value ?? "",
      ),
      name: _nameController.text.trim(),
      isShared: _shared,
      inputUnit: _inputUnit,
      productionLine: _selectedLine!.value,
      productionWipWarehouse: _selectedWarehouse!.value,
    );
    Failure? failure;
    if (widget.silo != null) {
      failure = await cubit.update(widget.silo!.id, draft);
    } else {
      failure = await cubit.create(draft);
    }
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (failure == null) {
      Navigator.of(context).pop(true);
    } else {
      showFailure(context, failure);
    }
  }

  PernitLookupItem<int> _lookupItem(ProductionLookup lookup) =>
      PernitLookupItem(
        value: lookup.id,
        label: lookup.label,
        subtitle: lookup.subtitle,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.silo != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? l10n.siloEdit : l10n.siloCreate)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: InputDecoration(labelText: l10n.siloCode),
                enabled: !_isSubmitting,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              SizedBox(height: 12.h),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.siloName),
                enabled: !_isSubmitting,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
              SizedBox(height: 12.h),
              if (isEditing)
                ListTile(
                  title: Text(l10n.siloProductionLine),
                  subtitle: Text(
                    widget.silo!.productionLineName ?? _selectedLine!.label,
                  ),
                )
              else
                PernitLookupAutocompleteField<int>(
                  fetchItems: (query) async {
                    final items = await context
                        .read<ProductionSiloCubit>()
                        .searchLines(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _selectedLine,
                  onSelected: (item) => setState(() => _selectedLine = item),
                  onCleared: () => setState(() => _selectedLine = null),
                  labelText: l10n.siloProductionLine,
                  hintText: l10n.siloProductionLine,
                  emptyText: l10n.commonNoResults,
                  errorText: '',
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
              SizedBox(height: 12.h),
              if (isEditing)
                ListTile(
                  title: Text(l10n.siloWarehouse),
                  subtitle: Text(
                    widget.silo!.warehouseName ?? _selectedWarehouse!.label,
                  ),
                )
              else
                PernitLookupAutocompleteField<int>(
                  fetchItems: (query) async {
                    final items = await context
                        .read<ProductionSiloCubit>()
                        .searchWipWarehouses(query);
                    return items.map(_lookupItem).toList(growable: false);
                  },
                  selectedItem: _selectedWarehouse,
                  onSelected: (item) =>
                      setState(() => _selectedWarehouse = item),
                  onCleared: () => setState(() => _selectedWarehouse = null),
                  labelText: l10n.siloWarehouse,
                  hintText: l10n.siloWarehouse,
                  emptyText: l10n.commonNoResults,
                  errorText: '',
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                ),
              SizedBox(height: 12.h),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.sharedSilo),
                subtitle: Text(l10n.sharedSiloHint),
                value: _shared,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _shared = value),
              ),
              TextFormField(
                controller: _capacityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                enabled: !_isSubmitting,
                decoration: InputDecoration(
                  labelText: l10n.siloVisualCapacity,
                  suffix: DropdownButton<String>(
                    value: _inputUnit,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(value: 'ton', child: Text(l10n.ton)),
                      DropdownMenuItem(
                        value: 'kg',
                        child: Text(l10n.bulkRawSaleKg),
                      ),
                    ],
                    onChanged: _isSubmitting
                        ? null
                        : (value) {
                            if (value == null || value == _inputUnit) return;
                            final previous = _capacityKg(
                              _capacityController.text,
                            );
                            setState(() {
                              _inputUnit = value;
                              if (previous != null) {
                                _capacityController.text =
                                    (double.parse(previous.value) /
                                            (value == 'ton' ? 1000 : 1))
                                        .toString();
                              }
                            });
                          },
                  ),
                ),
                validator: (value) {
                  if ((value ?? '').trim().isEmpty) return l10n.requiredField;
                  final kg = _capacityKg(value!);
                  if (kg == null ||
                      !kg.isPositive ||
                      (double.tryParse(kg.value) ?? 0) <
                          (widget.silo?.totalQuantityKg ?? 0)) {
                    return l10n.rawStorageSiloCapacityError;
                  }
                  return null;
                },
              ),
              SizedBox(height: 24.h),
              PernitButton(
                label: isEditing ? l10n.siloEdit : l10n.siloCreate,
                icon: Icons.save_outlined,
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
