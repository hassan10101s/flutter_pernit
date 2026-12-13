import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/screen_records/pernit_screen_record.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../orders/domain/usecases/search_warehouses_use_case.dart';
import '../../../orders/presentation/widgets/helpers.dart' show lookupItem;
import '../../../screen_records/presentation/bloc/screen_records_state.dart';
import '../bloc/settings_record_cubits.dart';

class RawStorageSiloForm extends StatelessWidget {
  const RawStorageSiloForm({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<RawStorageSiloRecordsCubit>(),
    child: const _Form(),
  );
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _capacity = TextEditingController();
  PernitLookupItem<int>? _warehouse;
  bool _saving = false;
  bool _showErrors = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _capacity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String? validateRequired(String? value) =>
        value?.trim().isNotEmpty == true ? null : l10n.commonFieldRequired;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.rawStorageSiloCreate)),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.rawStorageSiloPurpose),
                const SizedBox(height: 16),
                IgnorePointer(
                  ignoring: _saving,
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PernitLookupAutocompleteField<int>(
                          fetchItems: (query) async {
                            final result = await sl<SearchWarehousesUseCase>()(
                              search: query,
                            );
                            return switch (result) {
                              ApiSuccess(:final data) =>
                                data
                                    .where(
                                      (item) =>
                                          item.metadata['warehouse_type'] ==
                                          'raw_material',
                                    )
                                    .map(lookupItem)
                                    .toList(growable: false),
                              ApiFailure(:final failure) => throw StateError(
                                FailureMessageLocalizer.messageForFailure(
                                  l10n,
                                  failure,
                                ),
                              ),
                            };
                          },
                          selectedItem: _warehouse,
                          onSelected: (item) =>
                              setState(() => _warehouse = item),
                          onCleared: () => setState(() => _warehouse = null),
                          labelText: l10n.entryWarehouse,
                          hintText: l10n.rawStorageSiloWarehouseHint,
                          emptyText: l10n.commonNoResults,
                          errorText: l10n.failureServer,
                          loadingText: l10n.commonLoading,
                          retryText: l10n.commonRetry,
                        ),
                        if (_showErrors && _warehouse == null)
                          Text(
                            l10n.commonFieldRequired,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _name,
                          maxLength: 255,
                          enabled: !_saving,
                          decoration: InputDecoration(
                            labelText: l10n.siloName,
                            hintText: l10n.rawStorageSiloNameHint,
                            counterText: '',
                          ),
                          validator: validateRequired,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _code,
                          maxLength: 64,
                          enabled: !_saving,
                          decoration: InputDecoration(
                            labelText: l10n.siloCode,
                            counterText: '',
                          ),
                          validator: validateRequired,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _capacity,
                          enabled: !_saving,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: l10n.rawStorageSiloCapacity,
                            suffixText: l10n.ton,
                          ),
                          validator: (value) =>
                              value?.trim().isNotEmpty == true &&
                                  ErpDecimal.tryParseLocalizedTonsAsKg(value) ==
                                      null
                              ? l10n.rawStorageSiloCapacityError
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                PernitButton(
                  label: l10n.commonSave,
                  icon: Icons.save_outlined,
                  isLoading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (_form.currentState?.validate() != true || _warehouse == null) return;
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RawStorageSiloRecordsCubit>();
    final capacityKg = ErpDecimal.tryParseLocalizedTonsAsKg(_capacity.text);
    setState(() => _saving = true);
    await cubit.addRecord(
      PernitScreenRecord.api(
        title: _name.text.trim(),
        fields: {
          'name': _name.text.trim(),
          'code': _code.text.trim(),
          'warehouse': _warehouse!.value.toString(),
          'max_capacity_kg': ?capacityKg?.value,
        },
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    switch (cubit.state) {
      case ScreenRecordsLoaded():
        PernitFeedback.success(context, l10n.rawStorageSiloSaved);
        Navigator.of(context).pop();
      case ScreenRecordsError(:final failure):
        PernitFeedback.error(
          context,
          FailureMessageLocalizer.messageForFailure(l10n, failure),
        );
      default:
        break;
    }
  }
}
