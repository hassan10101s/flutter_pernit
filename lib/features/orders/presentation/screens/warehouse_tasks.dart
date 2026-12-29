import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_segmented_control.dart';
import '../../../../design_system/widgets/pernit_workflow_card.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../core/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/helpers/display_decimal.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/value_objects/erp_decimal.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../domain/warehouse.dart';
import '../bloc/warehouse_cubit.dart';
import '../widgets/dispatch_steps.dart';
import 'loading_screen.dart';

class WarehouseTasksPanel extends StatelessWidget {
  final bool loads;
  final WarehouseList? gateList;
  const WarehouseTasksPanel({super.key, this.gateList, required this.loads});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final first =
        gateList ?? (loads ? WarehouseList.products : WarehouseList.intake);
    final second = loads ? WarehouseList.raw : WarehouseList.history;
    return BlocProvider(
      key: ValueKey(first),
      create: (_) => sl<WarehouseCubit>()..load(first),
      child: BlocBuilder<WarehouseCubit, WarehouseTasks>(
        builder: (context, state) {
          final cubit = context.read<WarehouseCubit>();
          return Column(
            children: [
              if (gateList == null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: PernitSegmentedControl<WarehouseList>(
                          value: state.list,
                          onChanged: cubit.load,
                          items: [
                            PernitSegmentedControlItem(
                              value: first,
                              icon: loads
                                  ? Icons.inventory_2_outlined
                                  : Icons.move_to_inbox_outlined,
                              label: loads ? l.whProducts : l.whPending,
                            ),
                            PernitSegmentedControlItem(
                              value: second,
                              icon: loads ? Icons.grain : Icons.history,
                              label: loads ? l.whRaw : l.whHistory,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l.commonRetry,
                        onPressed: state.busy
                            ? null
                            : () => cubit.load(state.list),
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ),
              if (state.busy) const LinearProgressIndicator(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => cubit.load(state.list),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: state.rows.length + 1,
                    itemBuilder: (context, index) {
                      if (index == state.rows.length) {
                        if (state.busy) return const SizedBox.shrink();
                        if (state.error case final error?) {
                          return TextButton.icon(
                            onPressed: () => cubit.load(state.list),
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              FailureMessageLocalizer.messageForFailure(
                                l,
                                error,
                              ),
                            ),
                          );
                        }
                        if (state.more) {
                          return TextButton(
                            onPressed: () =>
                                cubit.load(state.list, append: true),
                            child: Text(l.whMore),
                          );
                        }
                        return state.rows.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(32),
                                child: Center(child: Text(l.whEmpty)),
                              )
                            : const SizedBox.shrink();
                      }
                      final row = state.rows[index];
                      final raw = state.list == WarehouseList.raw;
                      final history = state.list == WarehouseList.history;
                      final step = raw
                          ? _rawStep(row.status)
                          : switch (row.status) {
                              'waiting' => 0,
                              'draft' => 1,
                              'allocated' => 2,
                              _ => 3,
                            };
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PernitWorkflowCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  PernitIconDisc(
                                    raw
                                        ? Icons.grain_rounded
                                        : Icons.inventory_2_outlined,
                                    color: PernitColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          [row.name, row.package]
                                              .where((s) => s.isNotEmpty)
                                              .join(' • '),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color: PernitColors.textInk,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        if (loads)
                                          Text(
                                            row.number,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: PernitColors.textMuted,
                                                ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (loads) ...[
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: PernitWorkflowFact(
                                        icon: Icons.person_outline_rounded,
                                        label: l.salesOrderCustomer,
                                        value: row.customer,
                                      ),
                                    ),
                                    Expanded(
                                      child: PernitWorkflowFact(
                                        icon: Icons.scale_outlined,
                                        label: l.salesOrderDetailQuantity,
                                        value:
                                            '${displayCompactDecimal(row.quantity)} ${raw ? l.bulkRawSaleKg : l.ton}',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: PernitWorkflowFact(
                                        icon: Icons.warehouse_outlined,
                                        label: l.whSource,
                                        value: row.source,
                                      ),
                                    ),
                                    if (row.vehicle.isNotEmpty)
                                      Expanded(
                                        child: PernitWorkflowFact(
                                          icon: Icons.local_shipping_outlined,
                                          label: l.bulkRawSaleVehicle,
                                          value: row.vehicle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(
                                  height: 1,
                                  color: PernitColors.borderSoft,
                                ),
                                DispatchSteps(step),
                              ] else ...[
                                SelectableText('${l.whLot}  ${row.number}'),
                                Text(
                                  '${row.source} • ${l.whAccepted}  ${row.quantity}',
                                ),
                                if (history) ...[
                                  Text('${l.whReceived}  ${row.actual}'),
                                  SelectableText(
                                    '${l.whNumber}  ${row.receipt}',
                                  ),
                                ],
                              ],
                              if (raw && row.blocked)
                                Text(
                                  l.bulkSourceBlocked,
                                  style: TextStyle(color: PernitColors.danger),
                                )
                              else if (loads &&
                                  ((step == 0 || step == 3) !=
                                      (gateList != null)))
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    gateList == null
                                        ? l.gateWaitVehicle
                                        : l.gateWaitStock,
                                  ),
                                )
                              else if (!history &&
                                  (loads ||
                                      hasPermission(
                                        'erpsystem.receive_finished_batch_productionorder',
                                      ))) ...[
                                const SizedBox(height: 4),
                                PernitButton(
                                  onPressed: state.busy
                                      ? null
                                      : () async {
                                          await Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => row.line != null
                                                  ? LoadingScreen(
                                                      detail: row.line!,
                                                      gate: gateList != null,
                                                    )
                                                  : _TaskForm(
                                                      cubit: cubit,
                                                      initial: row,
                                                      raw: raw,
                                                      gate: gateList != null,
                                                    ),
                                            ),
                                          );
                                          if (context.mounted) {
                                            await cubit.load(state.list);
                                          }
                                        },
                                  label: loads
                                      ? gateList == null
                                            ? l.whAction
                                            : step == 0
                                            ? l.whArriveAction
                                            : l.whExitAction
                                      : l.whReceiveAction,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

int _rawStep(String status) => switch (status) {
  'draft' => 0,
  'arrived' => 1,
  'loading' => 2,
  'weighed' => 3,
  _ => 4,
};

class _TaskForm extends StatefulWidget {
  final WarehouseTask initial;
  final WarehouseCubit cubit;
  final bool raw, gate;
  const _TaskForm({
    required this.initial,
    required this.cubit,
    required this.raw,
    required this.gate,
  });
  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late WarehouseTask row = widget.initial;
  late String key = widget.cubit.newKey();
  late String driver = row.driver, vehicle = row.vehicle;
  String input = '';
  String? error;
  bool busy = false;
  ScalePhoto? photo;
  void change(VoidCallback update) => setState(() {
    update();
    key = widget.cubit.newKey();
    error = null;
  });
  Future<void> send(WarehouseAction action, Map<String, String> data) async {
    if (busy) return;
    if (action == WarehouseAction.rawWeigh) {
      final l = AppLocalizations.of(context)!;
      final confirmed = await showPernitConfirmationDialog(
        context: context,
        title: l.whSaveWeight,
        message:
            '${row.name} • ${row.source}\n${l.salesOrderDetailQuantity}  ${displayCompactDecimal(row.quantity)} ${l.bulkRawSaleKg}\n${l.whNet}  ${data["actual_scale_weight_kg"]} ${l.bulkRawSaleKg}',
        cancelLabel: l.screenCancelAction,
        confirmLabel: l.commonConfirm,
      );
      if (!mounted || !confirmed || busy) return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final result = await widget.cubit.submit((
      action: action,
      id: row.id,
      fields: data,
      photo: photo,
    ), key);
    if (!mounted) return;
    final l = AppLocalizations.of(context)!;
    setState(() {
      busy = false;
      switch (result) {
        case ApiSuccess(:final data):
          row = data;
          photo = null;
          input = '';
          key = widget.cubit.newKey();
        case ApiFailure(:final failure):
          error =
              failure.fieldErrors.values
                  .expand((v) => v)
                  .contains(
                    'inventory.raw_material_sale_fifo_stock_insufficient',
                  )
              ? l.bulkSourceBlocked
              : FailureMessageLocalizer.messageForFailure(l, failure);
        case null:
          error = l.whFailed;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final step = _rawStep(row.status);
    final done = widget.raw ? step == 4 : row.receipt.isNotEmpty;
    final parsed = ErpDecimal.tryParseLocalized(input);
    final count = int.tryParse(parsed?.value ?? '') ?? 0;
    final validCount = count > 0 && count <= 2147483647;
    final validKg =
        parsed != null &&
        parsed.isPositive &&
        RegExp(r'^\d{1,11}(\.\d{1,3})?$').hasMatch(parsed.value);
    final action = widget.raw
        ? [
            WarehouseAction.rawArrive,
            WarehouseAction.rawLoad,
            WarehouseAction.rawWeigh,
            WarehouseAction.rawExit,
          ][step.clamp(0, 3)]
        : WarehouseAction.receive;
    final perm = switch (action) {
      WarehouseAction.receive => 'receive_finished_batch_productionorder',
      WarehouseAction.rawWeigh => 'record_weight_loadingreceipt',
      WarehouseAction.rawExit => 'complete_loadingreceipt',
      _ => 'reserve_inventoryproduct',
    };
    final ready = switch (action) {
      WarehouseAction.receive => validCount,
      WarehouseAction.rawArrive =>
        vehicle.trim().isNotEmpty && driver.trim().isNotEmpty,
      WarehouseAction.rawWeigh => validKg && photo != null,
      _ => true,
    };
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.raw ? l.whLoads : l.productInventoryReceiveTab),
        ),
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: busy,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(row.name, style: Theme.of(context).textTheme.titleLarge),
                SelectableText(
                  widget.raw
                      ? '${row.customer} • ${row.number}'
                      : '${l.whLot}  ${row.number}',
                ),
                Text(widget.raw ? '${l.whSource}  ${row.source}' : row.source),
                if (widget.raw) ...[
                  Text(
                    '${displayCompactDecimal(row.quantity)} ${l.bulkRawSaleKg}',
                  ),
                  DispatchSteps(step),
                  if (step == 0) ...[
                    TextFormField(
                      initialValue: vehicle,
                      maxLength: 64,
                      decoration: InputDecoration(
                        labelText: l.bulkRawSaleVehicle,
                      ),
                      onChanged: (v) => change(() => vehicle = v),
                    ),
                    TextFormField(
                      initialValue: driver,
                      maxLength: 128,
                      decoration: InputDecoration(
                        labelText: l.bulkRawSaleDriver,
                      ),
                      onChanged: (v) => change(() => driver = v),
                    ),
                  ] else
                    Text('${row.driver} • ${row.vehicle}'),
                  if (step >= 3) Text('${l.whNet}  ${row.actual}'),
                ] else
                  Text('${l.whAccepted}  ${row.quantity}'),
                if (!done && (!widget.raw || step == 2)) ...[
                  const SizedBox(height: 18),
                  TextFormField(
                    key: const ValueKey('amount'),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: widget.raw,
                    ),
                    decoration: InputDecoration(
                      labelText: widget.raw ? l.whNet : l.whReceived,
                      errorText:
                          input.isEmpty || (widget.raw ? validKg : validCount)
                          ? null
                          : widget.raw
                          ? l.bulkRawSaleQuantityInvalid
                          : l.whInvalidCount,
                    ),
                    onChanged: (v) => change(() => input = v),
                  ),
                  if (widget.raw)
                    ScalePhotoField(
                      value: photo,
                      onChanged: (p) => change(() => photo = p),
                    ),
                ],
                const SizedBox(height: 18),
                if (busy) const LinearProgressIndicator(),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (done) ...[
                  const Icon(
                    Icons.check_circle,
                    color: PernitColors.success,
                    size: 46,
                  ),
                  if (!widget.raw)
                    Text(
                      '${l.whReceived}  ${row.actual}',
                      textAlign: TextAlign.center,
                    ),
                  SelectableText(
                    widget.raw ? l.whComplete : '${l.whNumber}  ${row.receipt}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (widget.raw &&
                      row.invoiceId != null &&
                      hasPermission('erpsystem.view_salesinvoice'))
                    TextButton.icon(
                      icon: const Icon(Icons.receipt_long),
                      label: Text(l.bulkRawSaleOpenInvoice),
                      onPressed: () => Navigator.pushNamed(
                        context,
                        Routes.salesInvoiceDetail,
                        arguments: row.invoiceId,
                      ),
                    ),
                  PernitButton(
                    onPressed: () => Navigator.pop(context),
                    label: MaterialLocalizations.of(context).closeButtonLabel,
                  ),
                ] else if (widget.raw && row.blocked)
                  Text(
                    l.bulkSourceBlocked,
                    style: TextStyle(color: PernitColors.danger),
                  )
                else if (widget.raw &&
                    ((step == 0 || step == 3) != widget.gate))
                  Text(widget.gate ? l.gateWaitStock : l.gateWaitVehicle)
                else if (hasPermission('erpsystem.$perm'))
                  PernitButton(
                    onPressed: busy || !ready
                        ? null
                        : () => send(action, switch (action) {
                            WarehouseAction.receive => {
                              'received_bags': '$count',
                            },
                            WarehouseAction.rawArrive => {
                              'vehicle_no': vehicle.trim(),
                              'driver_name': driver.trim(),
                            },
                            WarehouseAction.rawWeigh => {
                              'actual_scale_weight_kg': parsed!.value,
                            },
                            _ => <String, String>{},
                          }),
                    label: widget.raw
                        ? [
                            l.whArriveAction,
                            l.whLoadAction,
                            l.whSaveWeight,
                            l.whExitAction,
                          ][step]
                        : l.whReceiveAction,
                  )
                else
                  Text(l.whWaiting),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
