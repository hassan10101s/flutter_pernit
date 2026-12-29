import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_icon_button.dart';
import '../../domain/entities/raw_material_entry.dart';
import '../../domain/entities/raw_material_entry_lookup.dart';

class RawMaterialEntryForm extends StatefulWidget {
  final RawMaterialEntryLookups lookups;
  final bool isSubmitting;
  final bool isRefreshingLookups;
  final VoidCallback onRefreshLookups;
  final ValueChanged<RawMaterialEntryDraft> onSubmit;

  const RawMaterialEntryForm({
    super.key,
    required this.lookups,
    required this.isSubmitting,
    required this.isRefreshingLookups,
    required this.onRefreshLookups,
    required this.onSubmit,
  });

  @override
  State<RawMaterialEntryForm> createState() => _RawMaterialEntryFormState();
}

class _RawMaterialEntryFormState extends State<RawMaterialEntryForm> {
  final _quantityController = TextEditingController();
  final _vehicleController = TextEditingController();

  LookupOption? _purchaseOrderDetail;
  String? _driverName;
  RawMaterialHandlingMode? _handlingMode;
  String? _errorMessage;

  @override
  void didUpdateWidget(covariant RawMaterialEntryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selectedId = _purchaseOrderDetail?.id;
    if (selectedId == null || oldWidget.lookups == widget.lookups) return;
    _purchaseOrderDetail = null;
    for (final option in widget.lookups.purchaseOrderDetails) {
      if (option.id == selectedId) {
        _purchaseOrderDetail = option;
        break;
      }
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _vehicleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PernitColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.entryForm,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: PernitColors.textStrong,
                    fontWeight: PernitFontWeights.bold,
                  ),
                ),
              ),
              PernitIconButton(
                icon: Icons.sync_rounded,
                tooltip: l10n.entryRefreshLookups,
                onPressed: widget.isRefreshingLookups
                    ? null
                    : widget.onRefreshLookups,
                size: 40.r,
                iconSize: 22.r,
                backgroundColor: PernitColors.background,
                borderColor: PernitColors.border,
                foregroundColor: widget.isRefreshingLookups
                    ? PernitColors.transparent
                    : PernitColors.textInk,
                child: widget.isRefreshingLookups
                    ? SizedBox.square(
                        dimension: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
            ],
          ),
          verticalSpace(12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 980
                  ? 3
                  : constraints.maxWidth >= 640
                  ? 2
                  : 1;
              final spacing = 12.w;
              final width =
                  (constraints.maxWidth - (spacing * (columns - 1))) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: 12.h,
                children: [
                  _fieldBox(
                    width,
                    DropdownButtonFormField<RawMaterialHandlingMode>(
                      initialValue: _handlingMode,
                      decoration: InputDecoration(
                        labelText: l10n.entryHandlingMode,
                        prefixIcon: const Icon(Icons.inventory_2_outlined),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: RawMaterialHandlingMode.packaged,
                          child: Text(l10n.entryHandlingPackaged),
                        ),
                        DropdownMenuItem(
                          value: RawMaterialHandlingMode.bulk,
                          child: Text(l10n.entryHandlingBulk),
                        ),
                      ],
                      onChanged: (value) => setState(() {
                        _handlingMode = value;
                        _errorMessage = null;
                      }),
                    ),
                  ),
                  _fieldBox(
                    width,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.isRefreshingLookups)
                          const LinearProgressIndicator()
                        else
                          _LookupAutocompleteField(
                            label: l10n.entryPurchaseOrderDetail,
                            hint: l10n.entryPurchaseOrderDetailHint,
                            icon: Icons.receipt_long_outlined,
                            options: widget.lookups.purchaseOrderDetails,
                            selectedOption: _purchaseOrderDetail,
                            onSelected: _selectPurchaseOrderDetail,
                          ),
                        if (_purchaseOrderDetail != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            _poDetailSummary(l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: PernitColors.textMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _fieldBox(
                    width,
                    _LookupAutocompleteField(
                      label: l10n.entryDriver,
                      hint: l10n.entryDriverHint,
                      icon: Icons.person_outline,
                      options: widget.lookups.drivers,
                      onTextChanged: (value) => _driverName = value,
                      onSelected: (option) {
                        setState(() {
                          _driverName = option.label;
                        });
                      },
                    ),
                  ),
                  _fieldBox(
                    width,
                    TextFormField(
                      controller: _quantityController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,4}'),
                        ),
                      ],
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.entryQuantity,
                        hintText: l10n.entryQuantityHint,
                        prefixIcon: const Icon(Icons.scale_outlined),
                        // Live over-limit feedback while typing, so the
                        // user sees the purchase-order limit before
                        // trying to submit.
                        errorText: _exceedsAvailableQuantity
                            ? l10n.entryQuantityExceedsAvailable(
                                _formattedAvailableQuantity(l10n),
                              )
                            : null,
                      ),
                    ),
                  ),
                  _fieldBox(
                    width,
                    TextFormField(
                      controller: _vehicleController,
                      decoration: InputDecoration(
                        labelText: l10n.entryVehicleNo,
                        hintText: l10n.entryVehicleNoHint,
                        prefixIcon: const Icon(Icons.local_shipping_outlined),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (_errorMessage != null) ...[
            verticalSpace(10),
            Text(
              _errorMessage!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: PernitColors.danger),
            ),
          ],
          verticalSpace(14),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 260.w),
              child: PernitButton(
                label: l10n.entrySubmit,
                icon: Icons.add_task_outlined,
                isLoading: widget.isSubmitting,
                onPressed: widget.isSubmitting ? null : _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldBox(double width, Widget child) {
    return SizedBox(width: width, child: child);
  }

  void _selectPurchaseOrderDetail(LookupOption option) {
    setState(() {
      _purchaseOrderDetail = option;
      _errorMessage = null;
    });
  }

  double? get _availableQuantity =>
      double.tryParse(_purchaseOrderDetail?.availableQuantity ?? '');

  bool get _exceedsAvailableQuantity {
    final available = _availableQuantity;
    final quantity = double.tryParse(_quantityController.text.trim());
    return available != null && quantity != null && quantity > available + 1e-9;
  }

  String _formattedAvailableQuantity(AppLocalizations l10n) {
    final option = _purchaseOrderDetail!;
    return l10n.entryQuantityValue(
      option.availableQuantity!.trim(),
      option.unitName?.trim() ?? '',
    );
  }

  String _poDetailSummary(AppLocalizations l10n) {
    final option = _purchaseOrderDetail!;
    final supplier = option.supplierName?.trim();
    final supplierLabel = supplier != null && supplier.isNotEmpty
        ? '${l10n.entrySupplier}${l10n.entryMetaSeparator}$supplier'
        : l10n.entryNoSupplier;
    if (option.availableQuantity?.trim().isNotEmpty != true) {
      return supplierLabel;
    }
    return l10n.entryPoDetailSummary(
      supplierLabel,
      '${l10n.entryAvailableQuantity}${l10n.entryMetaSeparator}'
      '${l10n.entryQuantityValue(option.availableQuantity!.trim(), option.unitName?.trim() ?? '')}',
    );
  }

  void _submit() {
    final l10n = AppLocalizations.of(context)!;
    final quantity = double.tryParse(_quantityController.text.trim());
    if (_purchaseOrderDetail == null ||
        _handlingMode == null ||
        _vehicleController.text.trim().isEmpty ||
        _driverName?.trim().isEmpty != false ||
        quantity == null ||
        quantity <= 0) {
      setState(() => _errorMessage = l10n.entryRequiredFields);
      return;
    }
    if (_exceedsAvailableQuantity) {
      setState(
        () => _errorMessage = l10n.entryQuantityExceedsAvailable(
          _formattedAvailableQuantity(l10n),
        ),
      );
      return;
    }

    setState(() => _errorMessage = null);
    widget.onSubmit(
      RawMaterialEntryDraft(
        purchaseOrderDetailId: _purchaseOrderDetail!.id,
        quantityFromSupplier: quantity,
        vehicleNo: _blankAsNull(_vehicleController.text),
        driverName: _blankAsNull(_driverName),
        handlingMode: _handlingMode!,
      ),
    );
  }

  String? _blankAsNull(String? value) {
    final normalized = value?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }
}

class _LookupAutocompleteField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final List<LookupOption> options;
  final LookupOption? selectedOption;
  final ValueChanged<LookupOption> onSelected;
  final ValueChanged<String>? onTextChanged;

  const _LookupAutocompleteField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.options,
    this.selectedOption,
    required this.onSelected,
    this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Autocomplete<LookupOption>(
      key: ValueKey(
        'lookup-$label-${selectedOption?.id}-${selectedOption?.label}',
      ),
      initialValue: selectedOption == null
          ? null
          : TextEditingValue(text: selectedOption!.label),
      displayStringForOption: (option) => option.label,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        onTextChanged?.call(value.text);
        if (query.isEmpty) {
          return options;
        }
        return options.where((option) {
          return option.label.toLowerCase().contains(query) ||
              (option.subtitle?.toLowerCase().contains(query) ?? false);
        });
      },
      onSelected: onSelected,
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          onFieldSubmitted: (_) => onFieldSubmitted(),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, visibleOptions) {
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 3,
            borderRadius: BorderRadius.circular(8.r),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: 240.h,
                maxWidth: MediaQuery.sizeOf(context).width - 32.w,
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: visibleOptions.length,
                itemBuilder: (context, index) {
                  final option = visibleOptions.elementAt(index);
                  return ListTile(
                    dense: true,
                    title: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: option.subtitle == null
                        ? null
                        : Text(
                            option.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
