import 'plan_edit_sheet.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/value_objects/erp_decimal.dart';
import '../../../core/bloc/safe_cubit.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/domain/entities/workflow_info.dart';
import '../../../core/errors/api_result.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_code.dart';
import '../../../core/network/idempotency_interceptor.dart';
import '../../../core/localization/failure_message_localizer.dart';
import '../../../core/localization/generated/app_localizations.dart';
import '../../../core/routing/routes.dart';
import '../../../design_system/widgets/pernit_sheet_header.dart';
import '../../../design_system/widgets/pernit_button.dart';
import '../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../design_system/feedback/pernit_feedback.dart';
import '../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../design_system/tokens/pernit_colors.dart';
import '../../../design_system/widgets/pernit_error_view.dart';
import '../../../design_system/widgets/pernit_inline_empty.dart';
import '../../../design_system/widgets/pernit_loading_list.dart';
import '../../orders/domain/usecases/search_raw_materials_use_case.dart';
import '../domain/entities/production_silo.dart';
import '../domain/production_domain.dart';
import '../domain/production_workflow_domain.dart';
import '../domain/repos/production_silo_repository.dart';
import 'screens/production_silo_detail_screen.dart';
import 'screens/widgets/silo_transfer_dialog.dart';
import 'screens/widgets/silo_action_buttons.dart';
import '../../../core/constants/permissions.dart';
import '../../../design_system/utils/permission_helpers.dart';
import 'silo_mass_formatter.dart';

import '../../../design_system/widgets/pernit_segmented_control.dart';
import 'screens/widgets/silo_visual.dart';
part 'screens/packing_screen.dart';
part 'screens/material_origin_screen.dart';

sealed class ProductionWorkflowState extends Equatable {
  final ProductionWorkflowOrder? order;
  final WorkflowInfo? workflow;
  final List<EligibleMaterialSource> sources;
  final int? sourceRequirementId;
  final bool loading;
  final bool submitting;
  final Failure? failure;

  const ProductionWorkflowState({
    this.order,
    this.workflow,
    this.sources = const [],
    this.sourceRequirementId,
    this.loading = false,
    this.submitting = false,
    this.failure,
  });

  @override
  List<Object?> get props => [
    order,
    workflow,
    sources,
    sourceRequirementId,
    loading,
    submitting,
    failure,
  ];
}

final class ProductionWorkflowReady extends ProductionWorkflowState {
  const ProductionWorkflowReady({
    super.order,
    super.workflow,
    super.sources,
    super.sourceRequirementId,
  });
}

final class ProductionWorkflowLoading extends ProductionWorkflowState {
  const ProductionWorkflowLoading({super.order, super.workflow})
    : super(loading: true);
}

final class ProductionWorkflowSubmitting extends ProductionWorkflowState {
  const ProductionWorkflowSubmitting({required super.order, super.workflow})
    : super(submitting: true);
}

final class ProductionWorkflowFailure extends ProductionWorkflowState {
  const ProductionWorkflowFailure(
    Failure failure, {
    super.order,
    super.workflow,
  }) : super(failure: failure);
}

class ProductionWorkflowCubit extends SafeCubit<ProductionWorkflowState> {
  final ProductionWorkflowRepository _repository;
  final LoadProductionWorkflowUseCase _load;
  final ProductionSiloRepository _siloRepository;

  ProductionWorkflowCubit(this._repository, this._load, this._siloRepository)
    : super(const ProductionWorkflowReady());

  Future<void> load(int id) async {
    safeEmit(
      ProductionWorkflowLoading(order: state.order, workflow: state.workflow),
    );
    final result = await _load(id);
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionWorkflowReady(order: data.$1, workflow: data.$2));
      case ApiFailure(:final failure):
        safeEmit(
          ProductionWorkflowFailure(
            failure,
            order: state.order,
            workflow: state.workflow,
          ),
        );
    }
  }

  Future<List<EligibleMaterialSource>> loadSources(
    int orderId,
    int requirementId,
  ) async {
    final result = await _repository.loadEligibleSources(
      orderId,
      requirementId,
    );
    return switch (result) {
      ApiSuccess(:final data) => data.items,
      ApiFailure(:final failure) => _sourceFailure(failure),
    };
  }

  List<EligibleMaterialSource> _sourceFailure(Failure failure) {
    safeEmit(
      ProductionWorkflowFailure(
        failure,
        order: state.order,
        workflow: state.workflow,
      ),
    );
    return const [];
  }

  Future<List<ProductionLookup>> search(
    ProductionWorkflowLookupType type,
    String query, {
    int? productId,
    String? warehouseType,
  }) async {
    final result = await _repository.searchLookups(
      type,
      search: query,
      productId: productId,
      warehouseType: warehouseType,
    );
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<bool> reserve(List<MaterialReservationDraft> items) =>
      _write((id) => _repository.reserve(id, items));

  Future<bool> deliver(MaterialDeliveryDraft draft) =>
      _write((id) => _repository.deliver(id, draft));

  Future<ApiResult<ProductionMaterialAvailability>> checkAvailability(
    int orderId,
    int requirementId,
  ) => _repository.checkMaterialAvailability(orderId, requirementId);

  Future<ApiResult<List<EligibleMaterialSource>>> getStandaloneSources(
    int siloId,
    int materialId,
  ) => _repository.loadStandaloneSources(siloId, materialId);

  Future<ApiResult<bool>> loadSiloMaterial(
    int materialId,
    MaterialDeliveryDraft draft,
    String key,
  ) => _repository.loadSiloMaterial(materialId, draft, key);

  Future<bool> consume(MaterialConsumptionDraft draft) =>
      _write((id) => _repository.consume(id, draft));

  Future<bool> reverse(
    int consumptionId, {
    required String quantity,
    required String unit,
    required String reason,
  }) => _write(
    (id) => _repository.reverseConsumption(
      id,
      consumptionId,
      quantity: quantity,
      unit: unit,
      reason: reason,
    ),
  );

  Future<List<ProductionLookup>> searchSilos(String query) async {
    final result = await _siloRepository.fetchSilos(search: query);
    return switch (result) {
      ApiSuccess(:final data) =>
        data.items
            .map(
              (silo) => ProductionLookup(
                id: silo.id,
                label:
                    '${silo.productionLineName ?? silo.productionLine} • ${silo.code} — ${silo.name}',
              ),
            )
            .toList(growable: false),
      ApiFailure() => const [],
    };
  }

  Future<bool> transferSilo(int siloId, SiloTransferDraft draft) async {
    final result = await _siloRepository.transferSilo(siloId, draft);
    if (result case ApiSuccess()) return true;
    if (result case ApiFailure(:final failure)) {
      safeEmit(
        ProductionWorkflowFailure(
          failure,
          order: state.order,
          workflow: state.workflow,
        ),
      );
    }
    return false;
  }

  Future<bool> action(String endpointAction, {Map<String, dynamic>? data}) =>
      _write((id) => _repository.executeAction(id, endpointAction, data: data));

  Future<bool> _write(
    Future<ApiResult<bool>> Function(int orderId) request,
  ) async {
    final order = state.order;
    if (order == null || state.submitting || state.loading) return false;
    safeEmit(
      ProductionWorkflowSubmitting(order: order, workflow: state.workflow),
    );
    final result = await request(order.id);
    switch (result) {
      case ApiSuccess():
        await load(order.id);
        return true;
      case ApiFailure(:final failure):
        safeEmit(
          ProductionWorkflowFailure(
            failure,
            order: order,
            workflow: state.workflow,
          ),
        );
        return false;
    }
  }
}

sealed class ProductionCreateState extends Equatable {
  final bool submitting;
  final Failure? failure;
  final ProductionWorkflowOrder? created;
  const ProductionCreateState({
    this.submitting = false,
    this.failure,
    this.created,
  });
  @override
  List<Object?> get props => [submitting, failure, created];
}

final class ProductionCreateReady extends ProductionCreateState {
  const ProductionCreateReady();
}

final class ProductionCreateSubmitting extends ProductionCreateState {
  const ProductionCreateSubmitting() : super(submitting: true);
}

final class ProductionCreateFailure extends ProductionCreateState {
  const ProductionCreateFailure(Failure failure) : super(failure: failure);
}

final class ProductionCreateSuccess extends ProductionCreateState {
  const ProductionCreateSuccess(ProductionWorkflowOrder order)
    : super(created: order);
}

class ProductionCreateCubit extends SafeCubit<ProductionCreateState> {
  final ProductionWorkflowRepository _repository;
  ProductionCreateCubit(this._repository)
    : super(const ProductionCreateReady());

  Future<List<ProductionLookup>> search(
    ProductionWorkflowLookupType type,
    String query, {
    int? productId,
  }) async {
    final result = await _repository.searchLookups(
      type,
      search: query,
      productId: productId,
      warehouseType: type == ProductionWorkflowLookupType.warehouses
          ? 'finished_goods'
          : null,
    );
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<void> create(ProductionCreateDraft draft) async {
    safeEmit(const ProductionCreateSubmitting());
    final result = await _repository.createOrder(draft);
    switch (result) {
      case ApiSuccess(:final data):
        safeEmit(ProductionCreateSuccess(data));
      case ApiFailure(:final failure):
        safeEmit(ProductionCreateFailure(failure));
    }
  }
}

class ProductionCreateWorkflowScreen extends StatelessWidget {
  const ProductionCreateWorkflowScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ProductionCreateCubit>(),
    child: const _ProductionCreateView(),
  );
}

class _ProductionCreateView extends StatefulWidget {
  const _ProductionCreateView();
  @override
  State<_ProductionCreateView> createState() => _ProductionCreateViewState();
}

class _ProductionCreateViewState extends State<_ProductionCreateView> {
  final _quantity = TextEditingController();
  final _scheduled = TextEditingController();
  final _notes = TextEditingController();
  ProductionLookup? _product;
  ProductionLookup? _formula;
  ProductionLookup? _line;
  ProductionLookup? _warehouse;
  ProductionLookup? _salesOrder;
  String _unit = 'ton';

  @override
  void dispose() {
    _quantity.dispose();
    _scheduled.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductionCreateCubit, ProductionCreateState>(
      listener: (context, state) {
        if (state.failure != null) _failure(context, state.failure!);
        if (state.created != null) {
          PernitFeedback.success(context, l10n.productionOrderCreated);
          Navigator.of(context).pop(state.created!.id);
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.productionCreateOrder)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            _CreateLookup(
              type: ProductionWorkflowLookupType.products,
              label: l10n.productionProductName,
              selected: _product,
              onSelected: (value) => setState(() {
                _product = value;
                _formula = null;
              }),
            ),
            const SizedBox(height: 12),
            _CreateLookup(
              type: ProductionWorkflowLookupType.formulas,
              label: l10n.productionFormula,
              selected: _formula,
              productId: _product?.id,
              enabled: _product != null,
              onSelected: (value) => setState(() => _formula = value),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _quantity,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: l10n.productionPlannedQuantity,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _unit,
                  items: [
                    DropdownMenuItem(
                      value: 'kg',
                      child: Text(l10n.bulkRawSaleKg),
                    ),
                    DropdownMenuItem(value: 'ton', child: Text(l10n.ton)),
                  ],
                  onChanged: (value) => setState(() => _unit = value ?? 'kg'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _CreateLookup(
              type: ProductionWorkflowLookupType.productionLines,
              label: l10n.productionLine,
              selected: _line,
              onSelected: (value) => setState(() => _line = value),
            ),
            const SizedBox(height: 12),
            _CreateLookup(
              type: ProductionWorkflowLookupType.warehouses,
              label: l10n.productionWarehouse,
              selected: _warehouse,
              onSelected: (value) => setState(() => _warehouse = value),
            ),
            const SizedBox(height: 12),
            _CreateLookup(
              type: ProductionWorkflowLookupType.salesOrders,
              label:
                  '${l10n.productionSourceSalesOrder} (${l10n.catalogOptionalField})',
              selected: _salesOrder,
              optional: true,
              onSelected: (value) => setState(() => _salesOrder = value),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _scheduled,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.productionScheduledStart,
                hintText: l10n.productionScheduledStartHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.productionNotes),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: PernitButton(
            label: l10n.commonCreate,
            isLoading: state.submitting,
            onPressed: _submit,
          ),
        ),
      ),
    );
  }

  void _submit() {
    final draft = ProductionCreateDraft(
      productId: _product?.id ?? 0,
      formulaId: _formula?.id ?? 0,
      plannedQuantity:
          ErpDecimal.tryParseLocalized(_quantity.text)?.value ?? '',
      plannedUnit: _unit,
      outputMode: 'silo',
      productionLineId: _line?.id ?? 0,
      warehouseId: _warehouse?.id ?? 0,
      scheduledStart: DateTime.tryParse(_scheduled.text.trim()),
      sourceSalesOrderId: _salesOrder?.id,
      notes: _notes.text,
    );
    if (!draft.isValid) {
      PernitFeedback.warning(
        context,
        AppLocalizations.of(context)!.catalogFormInvalid,
      );
      return;
    }
    context.read<ProductionCreateCubit>().create(draft);
  }
}

enum SiloOrderAction { fill, consume }

typedef SiloOrderTarget = ({
  int siloId,
  int? productionLine,
  SiloOrderAction action,
});

class ProductionWorkflowScreen extends StatelessWidget {
  final int orderId;
  final SiloOrderTarget? siloTarget;
  const ProductionWorkflowScreen({
    super.key,
    required this.orderId,
    this.siloTarget,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ProductionWorkflowCubit>()..load(orderId),
    child: _ProductionWorkflowView(orderId: orderId, siloTarget: siloTarget),
  );
}

class _ProductionWorkflowView extends StatelessWidget {
  final int orderId;
  final SiloOrderTarget? siloTarget;
  const _ProductionWorkflowView({required this.orderId, this.siloTarget});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProductionWorkflowCubit, ProductionWorkflowState>(
      listener: (context, state) {
        if (state.failure != null) _failure(context, state.failure!);
      },
      builder: (context, state) {
        final order = state.order;
        if (state.loading && order == null) {
          return const Scaffold(body: PernitLoadingList());
        }
        if (order == null) {
          final failure = state.failure;
          return Scaffold(
            appBar: AppBar(title: Text(l10n.productionWorkflowTitle)),
            body: PernitErrorView(
              message: failure == null
                  ? l10n.failureUnknown
                  : FailureMessageLocalizer.messageForFailure(l10n, failure),
              actionLabel: l10n.commonRetry,
              onRetry: () =>
                  context.read<ProductionWorkflowCubit>().load(orderId),
            ),
          );
        }
        final target = siloTarget;
        final targetSilo = target == null
            ? null
            : order.silos.where((silo) => silo.id == target.siloId).firstOrNull;
        final materials = targetSilo?.rawMaterialId == null
            ? order.currentRequirements
            : order.currentRequirements.where(
                (requirement) =>
                    requirement.rawMaterialId == targetSilo!.rawMaterialId,
              );
        return Scaffold(
          appBar: AppBar(
            title: Text(
              target == null
                  ? (order.displayOrderNo ?? order.orderNo)
                  : target.action == SiloOrderAction.fill
                  ? l10n.productionDeliveryAction
                  : l10n.productionConsumptionAction,
            ),
            actions: [
              IconButton(
                tooltip: l10n.commonRetry,
                onPressed: state.submitting
                    ? null
                    : () => context.read<ProductionWorkflowCubit>().load(
                        order.id,
                      ),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: AbsorbPointer(
            absorbing: state.submitting,
            child: RefreshIndicator(
              onRefresh: () =>
                  context.read<ProductionWorkflowCubit>().load(order.id),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 90),
                children: [
                  if (targetSilo != null)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.storage_outlined),
                        title: Text(targetSilo.name),
                        subtitle: Text(
                          l10n.siloStockTons(
                            formatSiloTonsFromKgText(
                              targetSilo.availableQuantityKg,
                            ),
                          ),
                        ),
                        trailing: Text(order.displayOrderNo ?? order.orderNo),
                      ),
                    )
                  else
                    _OrderSummary(order: order),
                  const SizedBox(height: 12),
                  if (siloTarget == null)
                    _WorkflowActions(order: order, workflow: state.workflow),
                  const SizedBox(height: 12),
                  if (target == null && order.outputMode == 'silo') ...[
                    Material(
                      color: PernitColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      child: ListTile(
                        leading: Icon(
                          Icons.warehouse_outlined,
                          color: PernitColors.primary,
                        ),
                        title: Text(l10n.packTitle),
                        subtitle: Text(
                          '${l10n.packInside}  ${_mass(order.packingRemainingKg.toString(), l10n)}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            Routes.packingSilos,
                            arguments: order,
                          );
                          if (context.mounted) {
                            await context.read<ProductionWorkflowCubit>().load(
                              order.id,
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (target == null)
                    _OrderSections(order: order)
                  else if (materials.isEmpty)
                    PernitInlineEmpty(
                      icon: Icons.list_alt_rounded,
                      message: l10n.productionNoItems,
                    )
                  else
                    for (final requirement in materials)
                      _RequirementCard(
                        order: order,
                        requirement: requirement,
                        workflow: state.workflow,
                        siloTarget: siloTarget,
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String _number(num value) =>
    value.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');
String _mass(String kg, AppLocalizations l) =>
    '${formatSiloTonsFromKgText(kg)} ${l.ton}';

double _outputKg(ProductionWorkflowOrder o) => o.outputMode == 'silo'
    ? o.packingFilledKg
    : o.outputMode == 'bulk'
    ? [
        o.acceptedTons,
        o.rejectedTons,
        o.heldTons,
      ].fold<double>(0, (sum, q) => sum + (double.tryParse(q) ?? 0) * 1000)
    : o.batches.fold<double>(
        0,
        (sum, b) => sum + (double.tryParse(b.weightKg) ?? 0),
      );

String _stateLabel(ProductionWorkflowOrder o, AppLocalizations l) =>
    switch (o.status) {
      'completed' => l.prodDone,
      'aborted' => l.prodAborted,
      'cancelled' => l.prodCancelled,
      'planned' => l.prodPlan,
      _ =>
        o.outputMode == 'silo' && o.runtimeStatus == 'ended'
            ? l.packWait
            : o.runtimeStatus == 'stopped'
            ? l.prodStopped
            : o.status == 'partially_completed'
            ? l.prodPartial
            : l.prodRun,
    };

class _OrderSummary extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _OrderSummary({required this.order});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final planned =
        double.tryParse(
          order.plannedMaterialConsumptionKg ?? order.plannedQuantityKg,
        ) ??
        0;
    final consumed = double.tryParse(order.totalConsumedKg) ?? 0;
    final ratio = planned > 0 ? consumed / planned : 0.0;
    final output = _outputKg(order);
    final bulk = order.outputMode == 'bulk';
    final mode = order.outputMode == 'silo'
        ? l.packTitle
        : bulk
        ? l.prodLoose
        : l.prodPacked;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [PernitColors.primaryDark, PernitColors.primary],
        ),
      ),
      child: DefaultTextStyle(
        style: DefaultTextStyle.of(
          context,
        ).style.copyWith(color: PernitColors.textInverse, fontSize: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PernitColors.textInverse.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(_stateLabel(order, l)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              [
                order.productionLineName,
                order.formulaName,
                mode,
              ].where((t) => t.isNotEmpty).join('  •  '),
              style: const TextStyle(color: PernitColors.primarySurface),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final item in [
                  (l.prodPlan, order.plannedQuantityKg),
                  (l.prodInput, order.totalConsumedKg),
                  (l.prodOutput, output.toString()),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$1,
                          style: const TextStyle(
                            fontSize: 12,
                            color: PernitColors.primarySurface,
                          ),
                        ),
                        Text(
                          _mass(item.$2, l),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(8),
              color: PernitColors.liveDot,
              backgroundColor: PernitColors.inverseTrack,
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                const Icon(
                  Icons.warehouse_outlined,
                  color: PernitColors.inverseMuted,
                  size: 17,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(order.warehouseName)),
                Text(
                  '${(ratio * 100).toStringAsFixed(1)}%',
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
            if (output > 0)
              Text(
                '${l.prodGap}  ${_number(consumed - output)} ${l.bulkRawSaleKg}',
              ),
            if (bulk && output > 0)
              Text(
                '${l.prodApproved} ${_number(double.parse(order.acceptedTons))}  •  ${l.prodRejected} ${_number(double.parse(order.rejectedTons))}  •  ${l.prodHold} ${_number(double.parse(order.heldTons))} ${l.ton}',
              ),
          ],
        ),
      ),
    );
  }
}

class _RequirementCard extends StatelessWidget {
  final ProductionWorkflowOrder order;
  final ProductionRequirement requirement;
  final WorkflowInfo? workflow;

  final SiloOrderTarget? siloTarget;

  const _RequirementCard({
    required this.order,
    required this.requirement,
    required this.workflow,
    this.siloTarget,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final consume = _action(workflow, 'record_material_consumption');
    final target = siloTarget;
    final silos = order.silos
        .where(
          (silo) =>
              (target == null || silo.id == target.siloId) &&
              silo.rawMaterialId == requirement.rawMaterialId &&
              ErpDecimal.tryParse(silo.availableQuantityKg)?.isPositive == true,
        )
        .toList();
    final canChooseSilo = silos.isNotEmpty;
    final loadTargets = order.silos
        .where(
          (item) =>
              (target == null || target.siloId == item.id) &&
              (item.rawMaterialId == null ||
                  item.rawMaterialId == requirement.rawMaterialId),
        )
        .toList();
    final canLoad =
        _action(workflow, 'record_material_delivery')?.allowed == true &&
        loadTargets.isNotEmpty &&
        target?.action != SiloOrderAction.consume;
    final consumed = order.consumptions
        .where((c) => c.requirementId == requirement.id)
        .fold<double>(
          0,
          (sum, c) =>
              sum +
              (c.isReversal ? -1 : 1) *
                  (double.tryParse(c.consumedQuantityKg) ?? 0),
        );
    final remaining =
        (double.tryParse(requirement.requiredQuantityKg) ?? 0) - consumed;
    final met = remaining <= 0;
    final canConsume = consume?.allowed == true && canChooseSilo;
    return Card(
      color: PernitColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: PernitColors.borderMuted),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    requirement.rawMaterialName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (met)
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 19,
                    color: PernitColors.successInk,
                  ),
              ],
            ),
            Text(
              '${l10n.siloRequiredTons(formatSiloTonsFromKgText(requirement.requiredQuantityKg))}  •  ${l10n.prodRemain} ${formatSiloTons(met ? 0 : remaining)} ${l10n.ton}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (!met || canConsume) const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (target == null && !met)
                  _smallAction(
                    context,
                    l10n.productionCheckAvailability,
                    Icons.fact_check_outlined,
                    () => _checkAvailability(context, order, requirement),
                  ),
                if (canLoad)
                  _smallAction(
                    context,
                    l10n.siloFill,
                    Icons.add_circle_outline,
                    () => _fillRequirement(
                      context,
                      order,
                      requirement,
                      loadTargets,
                    ),
                  ),
                if (target?.action != SiloOrderAction.fill && canConsume)
                  _smallAction(
                    context,
                    l10n.productionConsumptionAction,
                    Icons.playlist_add_check_rounded,
                    consume?.allowed == true && canChooseSilo
                        ? () => _consumptionDialog(
                            context,
                            order,
                            requirement,
                            silos,
                          )
                        : null,
                  ),
              ],
            ),
            if (!met && !canChooseSilo && consume?.allowed == true)
              Text(l10n.prodNeedSilo),
          ],
        ),
      ),
    );
  }
}

class _WorkflowActions extends StatelessWidget {
  final ProductionWorkflowOrder order;
  final WorkflowInfo? workflow;
  const _WorkflowActions({required this.order, required this.workflow});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final definitions = <(String, String, IconData, String)>[
      ('finish_run', l10n.packFinish, Icons.done_all, 'finish-run'),
      (
        'start_production',
        l10n.productionStart,
        Icons.play_arrow_rounded,
        'start-production',
      ),
      (
        'stop_production',
        l10n.productionStop,
        Icons.stop_rounded,
        'stop-production',
      ),
      (
        'resume_production',
        l10n.productionResume,
        Icons.restart_alt_rounded,
        'resume-production',
      ),
      (
        'change_formula',
        l10n.productionChangeFormula,
        Icons.functions_rounded,
        'change-formula',
      ),
      (
        'receive_finished_batch',
        l10n.productionReceiveBatch,
        Icons.inventory_rounded,
        'receive-finished-batch',
      ),
      (
        'receive_bulk',
        l10n.prodReceiveLoose,
        Icons.scale_outlined,
        'receive-bulk',
      ),
      ('complete', l10n.productionComplete, Icons.task_alt_rounded, 'complete'),
      ('cancel', l10n.productionCancel, Icons.cancel_outlined, 'cancel'),
      ('abort', l10n.productionAbort, Icons.warning_amber_rounded, 'abort'),
    ];
    final visible = definitions
        .where((d) => _action(workflow, d.$1)?.allowed == true)
        .toList();
    final ar = l10n.localeName.startsWith('ar');
    final cubit = context.read<ProductionWorkflowCubit>();
    final more = visible
        .where((d) => ['abort', 'cancel', 'change_formula'].contains(d.$1))
        .toList();
    final primary = visible.where((d) => !more.contains(d)).toList();
    final busy = context.select(
      (ProductionWorkflowCubit c) => c.state.submitting || c.state.loading,
    );
    final blockers = _action(workflow, 'complete')?.blockers ?? [];
    final reason =
        blockers.any((b) => b.code == 'authorization.permission_denied')
        ? null
        : blockers.any(
            (b) => b.code == 'production.undecided_batches_remaining',
          )
        ? l10n.prodReview
        : blockers.any((b) => b.code.contains('ratio'))
        ? l10n.prodLimit
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (busy) const LinearProgressIndicator(),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (order.status == 'planned' &&
                hasPermission('erpsystem.change_productionorder'))
              OutlinedButton.icon(
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(ar ? 'تعديل الأمر' : 'Edit plan'),
                onPressed: busy
                    ? null
                    : () async {
                        final saved = await editPlanOrStorage(
                          context,
                          order.id,
                          lineName: order.productionLineName,
                          lineField: (id, name, select) =>
                              PernitLookupAutocompleteField<int>(
                                key: ValueKey(id),
                                selectedItem: PernitLookupItem(
                                  value: id,
                                  label: name,
                                ),
                                fetchItems: (query) async =>
                                    (await cubit.search(
                                          ProductionWorkflowLookupType
                                              .productionLines,
                                          query,
                                        ))
                                        .map(
                                          (r) => PernitLookupItem(
                                            value: r.id,
                                            label: r.label,
                                          ),
                                        )
                                        .toList(),
                                onSelected: (r) => select(r.value, r.label),
                                labelText: l10n.productionLine,
                                hintText: l10n.catalogLookupHint,
                                emptyText: l10n.catalogLookupEmpty,
                                errorText: l10n.catalogLookupError,
                                loadingText: l10n.commonLoading,
                                retryText: l10n.commonRetry,
                              ),
                        );
                        if (saved && context.mounted) {
                          await cubit.load(order.id);
                        }
                      },
              ),
            OutlinedButton.icon(
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(ar ? 'حالة الأمر' : 'Order status'),
              onPressed: busy
                  ? null
                  : () async {
                      final selected = await _showProductionSheet<String>(
                        context: context,
                        title:
                            '${ar ? "حالة الأمر" : "Order status"} • ${_stateLabel(order, l10n)}',
                        builder: (ctx) => Column(
                          children: [
                            if (visible.isEmpty)
                              Text(
                                ar
                                    ? 'لا توجد إجراءات متاحة لهذه الحالة بصلاحياتك الحالية'
                                    : 'No actions available for this state and role',
                              ),
                            for (final d in visible)
                              ListTile(
                                leading: Icon(d.$3),
                                title: Text(d.$2),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.pop(ctx, d.$1),
                              ),
                          ],
                        ),
                      );
                      if (selected != null && context.mounted) {
                        final d = visible.firstWhere((a) => a.$1 == selected);
                        await _runWorkflowAction(context, order, d.$1, d.$4);
                      }
                    },
            ),
            for (final d in primary)
              FilledButton.tonalIcon(
                onPressed: busy
                    ? null
                    : () => _runWorkflowAction(context, order, d.$1, d.$4),
                icon: Icon(d.$3, size: 18),
                label: Text(d.$2),
              ),
          ],
        ),
        if (_action(workflow, 'start_production')?.blockers.any(
              (b) => b.code == 'production.line_already_running',
            ) ==
            true)
          Text(l10n.prodBusy),
        if (order.status == 'in_progress' ||
            order.status == 'partially_completed')
          if ((double.tryParse(order.totalConsumedKg) ?? 0) == 0)
            Text(l10n.prodConsumeFirst)
          else if (reason != null)
            Text(reason, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

enum _Detail { requirements, silos, batches, history }

class _OrderSections extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _OrderSections({required this.order});

  List<ProductionRequirement> _visibleRequirements(
    ProductionWorkflowOrder value,
  ) => value.status == 'completed'
      ? value.phases
            .expand((phase) => phase.requirements)
            .toList(growable: false)
      : value.currentRequirements;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget row(
      _Detail section,
      IconData icon,
      String title,
      int count,
    ) => ListTile(
      key: ValueKey('production-section-${section.name}'),
      leading: Icon(icon, color: PernitColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: PernitColors.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(color: PernitColors.primary),
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
      onTap: () {
        final cubit = context.read<ProductionWorkflowCubit>();
        _showProductionSheet<void>(
          context: context,
          title: title,
          builder: (_) => BlocProvider.value(
            value: cubit,
            child:
                BlocBuilder<ProductionWorkflowCubit, ProductionWorkflowState>(
                  builder: (context, state) {
                    final order = state.order ?? this.order;
                    return AbsorbPointer(
                      absorbing: state.loading || state.submitting,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (state.loading || state.submitting)
                            const LinearProgressIndicator(),
                          if (section == _Detail.requirements) ...[
                            if (_visibleRequirements(order).isEmpty)
                              PernitInlineEmpty(
                                icon: Icons.list_alt_rounded,
                                message: l10n.productionNoItems,
                              ),
                            for (final requirement in _visibleRequirements(
                              order,
                            ))
                              _RequirementCard(
                                order: order,
                                requirement: requirement,
                                workflow: state.workflow,
                                siloTarget: null,
                              ),
                          ],
                          if (section == _Detail.silos) ...[
                            if (order.silos.length > 1 &&
                                order.silos.any(
                                  (s) =>
                                      (double.tryParse(s.availableQuantityKg) ??
                                          0) >
                                      0,
                                ) &&
                                _action(
                                      state.workflow,
                                      'transfer_silo',
                                    )?.allowed ==
                                    true)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton.icon(
                                  onPressed: () =>
                                      _transferSiloAction(context, order),
                                  icon: const Icon(Icons.swap_horiz_rounded),
                                  label: Text(l10n.productionTransferSilo),
                                ),
                              ),
                            if (order.silos.isEmpty)
                              PernitInlineEmpty(
                                icon: Icons.storage_rounded,
                                message: l10n.productionNoSilos,
                              )
                            else ...[
                              const SizedBox(height: 8),
                              ...order.silos.map(
                                (silo) => ListTile(
                                  leading: Icon(
                                    Icons.storage_rounded,
                                    color: PernitColors.primary,
                                  ),
                                  title: Text(
                                    '${silo.code} — ${silo.name}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(_balanceText(silo, l10n)),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  tileColor: PernitColors.surface,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ProductionSiloDetailScreen(
                                              siloId: silo.id,
                                            ),
                                      ),
                                    );
                                    if (context.mounted) {
                                      await context
                                          .read<ProductionWorkflowCubit>()
                                          .load(order.id);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ],
                          if (section == _Detail.batches)
                            _BatchesSection(order: order),
                          if (section == _Detail.history)
                            _HistorySection(
                              order: order,
                              canReverse:
                                  _action(
                                    state.workflow,
                                    'reverse_consumption',
                                  )?.allowed ==
                                  true,
                            ),
                        ],
                      ),
                    );
                  },
                ),
          ),
        );
      },
    );
    return Material(
      color: PernitColors.surface,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          row(
            _Detail.requirements,
            Icons.list_alt_rounded,
            l10n.productionRequirements,
            _visibleRequirements(order).length,
          ),
          const Divider(height: 1, indent: 50),
          row(
            _Detail.silos,
            Icons.storage_rounded,
            l10n.productionSiloBalances,
            order.silos.length,
          ),
          if (order.batches.isNotEmpty) ...[
            const Divider(height: 1, indent: 50),
            row(
              _Detail.batches,
              Icons.inventory_2_outlined,
              l10n.productionBatches,
              order.batches.length,
            ),
          ],
          const Divider(height: 1, indent: 50),
          row(
            _Detail.history,
            Icons.history_rounded,
            l10n.prodEvents,
            order.deliveries.length +
                order.consumptions.length +
                order.downtimes.length,
          ),
        ],
      ),
    );
  }
}

class _BatchesSection extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _BatchesSection({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (order.batches.isEmpty)
          PernitInlineEmpty(
            icon: Icons.inventory_2_outlined,
            message: l10n.productionNoBatches,
          )
        else ...[
          const SizedBox(height: 8),
          ...order.batches.map(
            (batch) => ListTile(
              leading: Icon(
                Icons.inventory_2_outlined,
                color: PernitColors.primary,
              ),
              title: Text(
                batch.batchCode,
                textDirection: TextDirection.ltr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                [
                  '${l10n.productionBagCount} ${batch.bagCount} • ${_mass(batch.weightKg, l10n)}',
                  if (batch.shareKg != null &&
                      double.tryParse(batch.shareKg!) !=
                          double.tryParse(batch.weightKg))
                    '${l10n.packShare} ${_mass(batch.shareKg!, l10n)}',
                ].join('\n'),
              ),
              trailing: PernitStatusBadge(
                label: batch.qcStatus == 'passed'
                    ? l10n.prodApproved
                    : batch.qcStatus == 'rejected'
                    ? l10n.prodRejected
                    : l10n.prodReview,
                tone: _tone(batch.qcStatus),
                minWidth: 0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              tileColor: PernitColors.surface,
              onTap: () async {
                await Navigator.pushNamed(
                  context,
                  Routes.productQualityWorkspace,
                  arguments: batch.ownerOrder ?? order.id,
                );
                if (context.mounted) {
                  await context.read<ProductionWorkflowCubit>().load(order.id);
                }
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _HistorySection extends StatelessWidget {
  final ProductionWorkflowOrder order;
  final bool canReverse;
  const _HistorySection({required this.order, required this.canReverse});
  double remaining(ProductionConsumption item) =>
      (double.tryParse(item.consumedQuantityKg) ?? 0) -
      order.consumptions
          .where((c) => c.reversesConsumptionId == item.id)
          .fold<double>(
            0,
            (sum, c) => sum + (double.tryParse(c.consumedQuantityKg) ?? 0),
          );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (order.deliveries.isNotEmpty) ...[
          _SectionHeader(
            icon: Icons.move_to_inbox_outlined,
            title: l10n.productionDeliveries,
            subtitle: l10n.productionDeliveriesSubtitle,
          ),
          const SizedBox(height: 8),
          ...order.deliveries.map(
            (item) => ListTile(
              leading: Icon(
                item.varianceWarning
                    ? Icons.warning_amber_rounded
                    : Icons.move_to_inbox_outlined,
              ),
              title: Text(item.sourceLabel),
              subtitle: Text(_mass(item.deliveredQuantityKg, l10n)),
            ),
          ),
          const SizedBox(height: 16),
        ],
        _SectionHeader(
          icon: Icons.remove_circle_outline,
          title: l10n.productionConsumptions,
          subtitle: l10n.productionConsumptionsSubtitle,
        ),
        if (order.consumptions.isEmpty)
          PernitInlineEmpty(
            icon: Icons.remove_circle_outline,
            message: l10n.productionNoConsumptions,
          )
        else ...[
          const SizedBox(height: 8),
          ...order.consumptions.map(
            (item) => ListTile(
              leading: Icon(
                item.isReversal
                    ? Icons.undo_rounded
                    : Icons.remove_circle_outline,
              ),
              title: Text(item.rawMaterialName),
              subtitle: Text(_mass(item.consumedQuantityKg, l10n)),
              trailing: !canReverse || item.isReversal || remaining(item) <= 0
                  ? null
                  : IconButton(
                      tooltip: l10n.productionReverseAction,
                      onPressed: () =>
                          _reverseDialog(context, item, remaining(item)),
                      icon: const Icon(Icons.undo_rounded),
                    ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        _SectionHeader(
          icon: Icons.pause_circle_outlined,
          title: l10n.productionDowntimeHistory,
          subtitle: l10n.productionDowntimeSubtitle,
        ),
        if (order.downtimes.isEmpty)
          PernitInlineEmpty(
            icon: Icons.pause_circle_outlined,
            message: l10n.productionNoDowntimes,
          )
        else ...[
          const SizedBox(height: 8),
          ...order.downtimes.map(
            (item) => ListTile(
              leading: const Icon(Icons.pause_circle_outlined),
              title: Text(item.reason),
              subtitle: Text(
                '${item.operatorName}  ${item.startedAt.toLocal().toString().split(".").first}',
              ),
              trailing: item.endedAt != null
                  ? Text(
                      item.durationSeconds != null
                          ? '${item.durationSeconds! ~/ 60}${l10n.productionMinutesShort}'
                          : '',
                    )
                  : Text(l10n.prodStopped),
            ),
          ),
        ],
      ],
    );
  }
}

class _SourceSiloPicker extends StatelessWidget {
  final List<ProductionSiloBalance> silos;
  const _SourceSiloPicker({required this.silos});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: silos
          .map(
            (silo) => ListTile(
              title: Text('${silo.code} — ${silo.name}'),
              subtitle: Text(_balanceText(silo, l10n)),
              onTap: () => Navigator.pop(context, silo),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _CreateLookup extends StatelessWidget {
  final ProductionWorkflowLookupType type;
  final String label;
  final ProductionLookup? selected;
  final ValueChanged<ProductionLookup?> onSelected;
  final int? productId;
  final bool enabled;
  final bool optional;

  const _CreateLookup({
    required this.type,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.productId,
    this.enabled = true,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!enabled) {
      return InputDecorator(
        decoration: InputDecoration(labelText: label, enabled: false),
        child: const Text('-'),
      );
    }
    final cubit = context.read<ProductionCreateCubit>();
    return PernitLookupAutocompleteField<int>(
      key: ValueKey('$type-${selected?.id}'),
      selectedItem: selected == null
          ? null
          : PernitLookupItem(value: selected!.id, label: selected!.label),
      fetchItems: (query) async =>
          (await cubit.search(type, query, productId: productId))
              .map(
                (item) => PernitLookupItem(
                  value: item.id,
                  label: item.label,
                  subtitle: item.subtitle,
                ),
              )
              .toList(growable: false),
      onSelected: (item) => onSelected(
        ProductionLookup(
          id: item.value,
          label: item.label,
          subtitle: item.subtitle,
        ),
      ),
      onCleared: optional ? () => onSelected(null) : null,
      labelText: label,
      hintText: l10n.catalogLookupHint,
      emptyText: l10n.catalogLookupEmpty,
      errorText: l10n.catalogLookupError,
      loadingText: l10n.commonLoading,
      retryText: l10n.commonRetry,
    );
  }
}

Future<T?> _showProductionSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
}) async {
  ModalRoute<dynamic>? route;
  final result = await showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: PernitColors.surface,
    builder: (sheetContext) {
      route = ModalRoute.of(sheetContext);
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitSheetHeader(title: title),
                const SizedBox(height: 16),
                builder(sheetContext),
              ],
            ),
          ),
        ),
      );
    },
  );
  await route?.completed;
  return result;
}

Future<void> _checkAvailability(
  BuildContext context,
  ProductionWorkflowOrder order,
  ProductionRequirement requirement,
) async {
  final result = await context
      .read<ProductionWorkflowCubit>()
      .checkAvailability(order.id, requirement.id);
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  switch (result) {
    case ApiFailure(:final failure):
      PernitFeedback.error(
        context,
        FailureMessageLocalizer.messageForFailure(l10n, failure),
      );
    case ApiSuccess(:final data):
      String tons(String kilograms) =>
          '${formatSiloTonsFromKgText(kilograms)} ${l10n.ton}';
      await _showProductionSheet<void>(
        context: context,
        title: requirement.rawMaterialName,
        builder: (sheetContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in [
              data.sufficient
                  ? l10n.productionAvailabilityEnough
                  : l10n.productionAvailabilityShort,
              l10n.productionAvailabilityRequired(tons(data.requiredKg)),
              l10n.productionAvailabilityWarehouse(tons(data.warehouseKg)),
              l10n.productionAvailabilitySilo(tons(data.lineSiloKg)),
              l10n.productionAvailabilityAdvisory,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(line),
              ),
            const SizedBox(height: 8),
            PernitButton(
              label: l10n.commonConfirm,
              onPressed: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      );
  }
}

Future<bool> openStandaloneSiloLoad(
  BuildContext context,
  ProductionSilo silo, {
  int? selectedMaterialId,
  String? selectedMaterialName,
  int? selectedReworkLot,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (selectedMaterialId != null &&
      silo.currentRawMaterial != null &&
      selectedMaterialId != silo.currentRawMaterial) {
    PernitFeedback.warning(context, l10n.qcDifferent);
    return false;
  }
  final materialId = silo.currentRawMaterial ?? selectedMaterialId;
  final material = materialId == null
      ? await showModalBottomSheet<PernitLookupItem<int>>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: PernitColors.surface,
          builder: (sheetContext) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PernitSheetHeader(title: l10n.productionSiloStandaloneLoad),
                const SizedBox(height: 12),
                PernitLookupAutocompleteField<int>(
                  fetchItems: (query) async {
                    final result = await sl<SearchRawMaterialsUseCase>()(
                      search: query,
                    );
                    return switch (result) {
                      ApiSuccess(:final data) => [
                        for (final item in data)
                          PernitLookupItem(
                            value: item.id,
                            label: item.label,
                            subtitle: item.subtitle,
                          ),
                      ],
                      ApiFailure(:final failure) => throw StateError(
                        FailureMessageLocalizer.messageForFailure(
                          l10n,
                          failure,
                        ),
                      ),
                    };
                  },
                  labelText: l10n.bulkRawSaleMaterial,
                  hintText: l10n.commonSearch,
                  emptyText: l10n.commonNoResults,
                  errorText: l10n.failureServer,
                  loadingText: l10n.commonLoading,
                  retryText: l10n.commonRetry,
                  onSelected: (selection) =>
                      Navigator.pop(sheetContext, selection),
                ),
              ],
            ),
          ),
        )
      : PernitLookupItem(
          value: materialId,
          label:
              silo.rawMaterialName ??
              selectedMaterialName ??
              l10n.bulkRawSaleMaterial,
        );
  if (material == null || !context.mounted) return false;
  final cubit = sl<ProductionWorkflowCubit>();
  try {
    final result = await cubit.getStandaloneSources(silo.id, material.value);
    if (!context.mounted) return false;
    if (result case ApiFailure(:final failure)) {
      PernitFeedback.error(
        context,
        FailureMessageLocalizer.messageForFailure(l10n, failure),
      );
      return false;
    }
    final sources = (result as ApiSuccess<List<EligibleMaterialSource>>).data
        .where(
          (source) =>
              selectedReworkLot == null ||
              (source.sourceType == 'rework_lot' &&
                  source.id == selectedReworkLot),
        )
        .toList();
    if (sources.isEmpty) {
      PernitFeedback.warning(context, l10n.productionNoEligibleSources);
      return false;
    }
    final draft = await showModalBottomSheet<MaterialDeliveryDraft>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: PernitColors.surface,
      builder: (_) => _DeliverySheet(
        materialName: material.label,
        sources: sources,
        silo: silo,
      ),
    );
    if (draft == null || !context.mounted) return false;
    final key = sl<IdempotencyKeyFactory>().startOperation().key;
    while (context.mounted) {
      final submitted = await cubit.loadSiloMaterial(
        material.value,
        draft,
        key,
      );
      if (!context.mounted) return false;
      switch (submitted) {
        case ApiSuccess():
          PernitFeedback.success(context, l10n.productionSiloLoadSaved);
          return true;
        case ApiFailure(:final failure):
          final uncertain =
              const {
                FailureCode.timeout,
                FailureCode.network,
                FailureCode.server,
                FailureCode.unknown,
              }.contains(failure.code) ||
              failure.serverCode == 'request.idempotency_in_progress';
          if (!uncertain) {
            PernitFeedback.error(
              context,
              FailureMessageLocalizer.messageForFailure(l10n, failure),
            );
            return false;
          }
          final retry = await showPernitConfirmationDialog(
            context: context,
            title: l10n.productionSiloStandaloneLoad,
            message: l10n.productionSiloLoadUncertain,
            confirmLabel: l10n.commonRetry,
            cancelLabel: l10n.commonCancel,
          );
          if (!retry) return false;
      }
    }
    return false;
  } finally {
    await cubit.close();
  }
}

Future<void> _fillRequirement(
  BuildContext context,
  ProductionWorkflowOrder order,
  ProductionRequirement requirement,
  List<ProductionSiloBalance> targets,
) async {
  final l10n = AppLocalizations.of(context)!;
  final selected = targets.length == 1
      ? targets.first
      : await _showProductionSheet<ProductionSiloBalance>(
          context: context,
          title: l10n.productionSiloStandaloneLoad,
          builder: (sheet) => Column(
            children: [
              for (final target in targets)
                ListTile(
                  leading: const Icon(Icons.storage_outlined),
                  title: Text(target.name),
                  subtitle: Text(_balanceText(target, l10n)),
                  onTap: () => Navigator.pop(sheet, target),
                ),
            ],
          ),
        );
  if (selected == null || !context.mounted) return;
  final cubit = context.read<ProductionWorkflowCubit>();
  final result = await sl<ProductionSiloRepository>().fetchSilo(selected.id);
  if (!context.mounted) return;
  switch (result) {
    case ApiFailure(:final failure):
      PernitFeedback.error(
        context,
        FailureMessageLocalizer.messageForFailure(l10n, failure),
      );
    case ApiSuccess(:final data):
      final saved = await openStandaloneSiloLoad(
        context,
        data,
        selectedMaterialId: requirement.rawMaterialId,
        selectedMaterialName: requirement.rawMaterialName,
      );
      if (saved && context.mounted) await cubit.load(order.id);
  }
}

Future<void> _consumptionDialog(
  BuildContext context,
  ProductionWorkflowOrder order,
  ProductionRequirement requirement,
  List<ProductionSiloBalance> silos,
) async {
  final l10n = AppLocalizations.of(context)!;
  final quantity = TextEditingController();
  ProductionSiloBalance? silo = silos.firstOrNull;
  var unit = silo?.inputUnit ?? 'ton';
  final result = await _showProductionSheet<MaterialConsumptionDraft>(
    context: context,
    title: l10n.productionConsumptionAction,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.productionSiloFifoConsumption),
          if (silo?.isExpired == true) _expiryAlert(l10n),
          const SizedBox(height: 12),
          DropdownButtonFormField<ProductionSiloBalance>(
            initialValue: silo,
            decoration: InputDecoration(labelText: l10n.prodSource),
            items: silos
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      '${item.name} • ${_mass(item.availableQuantityKg, l10n)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(growable: false),
            onChanged: silos.length == 1
                ? null
                : (value) => setState(() {
                    silo = value;
                    unit = value?.inputUnit ?? "ton";
                  }),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.productionQuantity),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: ValueKey(silo?.id),
            initialValue: unit,
            items: [
              DropdownMenuItem(value: 'kg', child: Text(l10n.bulkRawSaleKg)),
              DropdownMenuItem(value: 'ton', child: Text(l10n.ton)),
            ],
            onChanged: (value) => setState(() => unit = value ?? 'kg'),
          ),
          const SizedBox(height: 16),
          PernitButton(
            label: l10n.commonSave,
            onPressed: () {
              final draft = MaterialConsumptionDraft(
                requirementId: requirement.id,
                siloId: silo?.id ?? 0,
                quantity:
                    ErpDecimal.tryParseLocalized(quantity.text)?.value ?? '',
                unit: unit,
              );
              final kg =
                  (double.tryParse(draft.quantity) ?? 0) *
                  (unit == 'ton' ? 1000 : 1);
              if (!draft.isValid ||
                  kg >
                      (double.tryParse(silo?.availableQuantityKg ?? '') ?? 0)) {
                PernitFeedback.warning(context, l10n.prodInvalid);
                return;
              }
              Navigator.pop(sheetContext, draft);
            },
          ),
        ],
      ),
    ),
  );
  quantity.dispose();
  if (result == null || !context.mounted) return;
  final ok = await context.read<ProductionWorkflowCubit>().consume(result);
  if (ok && context.mounted) _success(context);
}

Future<void> _reverseDialog(
  BuildContext context,
  ProductionConsumption consumption,
  double remaining,
) async {
  final l10n = AppLocalizations.of(context)!;
  final quantity = TextEditingController();
  final reason = TextEditingController();
  final confirmed = await _showProductionSheet<bool>(
    context: context,
    title: l10n.productionReverseAction,
    builder: (sheetContext) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: quantity,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText:
                '${l10n.prodReversible} ${_number(remaining)} ${l10n.bulkRawSaleKg}',
            suffixText: l10n.bulkRawSaleKg,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: reason,
          decoration: InputDecoration(labelText: l10n.productionReason),
        ),
        const SizedBox(height: 16),
        PernitButton(
          label: l10n.productionReverseAction,
          onPressed: () => Navigator.pop(sheetContext, true),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    final ok = await context.read<ProductionWorkflowCubit>().reverse(
      consumption.id,
      quantity: ErpDecimal.tryParseLocalized(quantity.text)?.value ?? '',
      unit: 'kg',
      reason: reason.text,
    );
    if (ok && context.mounted) _success(context);
  }
  quantity.dispose();
  reason.dispose();
}

String _formatSourceDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

String _sourceTitle(EligibleMaterialSource source) {
  final title = source.label.trim();
  if (title.isNotEmpty) return title;
  if (source.receiptBatchCode.trim().isNotEmpty) {
    return source.receiptBatchCode.trim();
  }
  return source.rawMaterialName.trim();
}

/// تفاصيل المصدر سطرًا سطرًا: التاريخ والمورّد والكمية المتاحة وأي بيانات
/// وصفية أرسلها الخادم، دون إعادة الكود الظاهر أصلًا في العنوان.
List<String> _sourceDetailLines(
  AppLocalizations l10n,
  EligibleMaterialSource source, {
  required String title,
}) {
  final lines = <String>[
    l10n.siloAvailableTons(
      formatSiloTonsFromKgText(source.availableQuantityKg),
    ),
    if (source.supplierName?.trim().isNotEmpty ?? false)
      l10n.siloSourceSupplier(source.supplierName!.trim()),
    if (source.expiryDate != null)
      '${l10n.entryExpiryDate} ${source.expiryDate}',
    if (source.receivedAt != null)
      l10n.siloSourceDate(_formatSourceDate(source.receivedAt!)),
    if (source.warehouseName?.trim().isNotEmpty ?? false)
      l10n.siloSourceWarehouse(source.warehouseName!.trim()),
    if (source.receiptBatchCode.trim().isNotEmpty &&
        source.receiptBatchCode.trim() != title)
      l10n.siloSourceBatch(source.receiptBatchCode.trim()),
    if (source.supplierLotNo.trim().isNotEmpty)
      l10n.siloSourceLot(source.supplierLotNo.trim()),
    if (source.availableBags != null)
      l10n.siloSourceBags('${source.availableBags}'),
  ];
  return lines;
}

String _sourceDropdownLabel(
  AppLocalizations l10n,
  EligibleMaterialSource source,
) {
  final title = _sourceTitle(source);
  final details = _sourceDetailLines(l10n, source, title: title).join(' • ');
  final label = details.isEmpty ? title : '$title • $details';
  if (!source.isExpired) return label;
  final code = source.receiptBatchCode;
  return '${l10n.productionExpired} • ${code.isEmpty ? title : code.split('-').last}';
}

/// بطاقة ملخص المصدر المختار في شحن الصومعة.
class _SourceSummaryCard extends StatelessWidget {
  final EligibleMaterialSource source;

  const _SourceSummaryCard({required this.source});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final title = _sourceTitle(source);
    final lines = _sourceDetailLines(l10n, source, title: title);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PernitColors.primarySurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 18,
                color: PernitColors.primaryDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: PernitColors.primaryDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (source.isExpired) _expiryAlert(l10n),
          if (source.rawMaterialName.trim().isNotEmpty &&
              source.rawMaterialName.trim() != title) ...[
            const SizedBox(height: 4),
            Text(
              source.rawMaterialName.trim(),
              style: text.bodySmall?.copyWith(color: PernitColors.textMuted),
            ),
          ],
          const SizedBox(height: 8),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                line,
                style: text.bodySmall?.copyWith(color: PernitColors.textInk),
              ),
            ),
        ],
      ),
    );
  }
}

class _DeliverySheet extends StatefulWidget {
  final String materialName;
  final List<EligibleMaterialSource> sources;
  final ProductionSilo silo;

  const _DeliverySheet({
    required this.materialName,
    required this.sources,
    required this.silo,
  });

  @override
  State<_DeliverySheet> createState() => _DeliverySheetState();
}

class _DeliverySheetState extends State<_DeliverySheet> {
  late EligibleMaterialSource _source;
  String _unit = "ton";
  final _weight = TextEditingController();
  final _bags = TextEditingController();
  XFile? _image;

  @override
  void initState() {
    super.initState();
    _source = widget.sources.first;
    _unit = widget.silo.inputUnit;
  }

  @override
  void dispose() {
    _weight.dispose();
    _bags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRework = _source.sourceType == 'rework_lot';
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PernitSheetHeader(
                title: l10n.productionSiloStandaloneLoad,
                subtitle: Text(widget.materialName),
              ),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.storage_rounded),
                title: Text(widget.silo.name),
                subtitle: Text(
                  l10n.siloStockTons(
                    formatSiloTons(widget.silo.totalQuantityKg ?? 0),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<EligibleMaterialSource>(
                initialValue: _source,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.siloDeliverySource),
                items: [
                  for (final source in widget.sources)
                    DropdownMenuItem(
                      value: source,
                      child: Text(
                        _sourceDropdownLabel(l10n, source),
                        style: source.isExpired
                            ? const TextStyle(color: PernitColors.danger)
                            : null,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (source) {
                  if (source == null || source == _source) return;
                  setState(() {
                    _source = source;
                    _image = null;
                    _bags.clear();
                    _weight.clear();
                  });
                },
              ),
              const SizedBox(height: 10),
              _SourceSummaryCard(source: _source),
              const SizedBox(height: 12),
              if (isRework) ...[
                TextField(
                  controller: _bags,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.productionBagCount,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: isRework
                      ? l10n.productionActualQuantity
                      : l10n.productionQuantity,
                  suffix: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: DropdownButton<String>(
                      value: _unit,
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(value: 'ton', child: Text(l10n.ton)),
                        DropdownMenuItem(
                          value: 'kg',
                          child: Text(l10n.bulkRawSaleKg),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => _unit = value ?? 'ton'),
                    ),
                  ),
                  prefixIcon: const Icon(Icons.scale_outlined),
                ),
              ),
              if (!_source.isBulk)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.productionScaleImageOptional),
                  subtitle: Text(
                    _image?.name ?? l10n.productionSelectScaleImageOptional,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_image != null)
                        IconButton(
                          tooltip: l10n.commonCancel,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() => _image = null),
                        ),
                      const Icon(Icons.camera_alt_outlined),
                    ],
                  ),
                  onTap: () async {
                    final source = _source;
                    final file = await ImagePicker().pickImage(
                      source: ImageSource.camera,
                      imageQuality: 85,
                    );
                    if (mounted && _source == source && file != null) {
                      setState(() => _image = file);
                    }
                  },
                ),
              const SizedBox(height: 18),
              PernitButton(
                label: l10n.productionSiloStandaloneLoad,
                icon: Icons.move_to_inbox_outlined,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    final value = ErpDecimal.tryParseLocalized(_weight.text);
    final isRework = _source.sourceType == 'rework_lot';
    final quantity = value?.toJson() ?? '';
    final draft = MaterialDeliveryDraft(
      siloId: widget.silo.id,
      source: _source,
      quantity: isRework ? '' : quantity,
      unit: _unit,
      bagCount: isRework ? int.tryParse(_bags.text) : null,
      actualQuantity: isRework ? quantity : null,
      weightImagePath: _image?.path,
    );
    final quantityKg =
        (double.tryParse(quantity) ?? 0) * (_unit == 'ton' ? 1000 : 1);
    final remainingCapacity = widget.silo.maxCapacityKg == null
        ? double.infinity
        : widget.silo.maxCapacityKg! - (widget.silo.totalQuantityKg ?? 0);
    if (quantityKg > remainingCapacity) {
      PernitFeedback.warning(context, AppLocalizations.of(context)!.qcCapacity);
      return;
    }
    if (draft.isValidLoad) {
      Navigator.pop(context, draft);
    } else {
      PernitFeedback.warning(
        context,
        AppLocalizations.of(context)!.catalogFormInvalid,
      );
    }
  }
}

Future<void> _runWorkflowAction(
  BuildContext context,
  ProductionWorkflowOrder order,
  String code,
  String endpointAction,
) async {
  final l10n = AppLocalizations.of(context)!;
  Map<String, dynamic> data = const {};
  if (code == 'finish_run') {
    final ok = await _confirmPacking(
      context: context,
      title: l10n.packFinish,
      message:
          '${l10n.packFinishHint}\n${l10n.prodGap}  ${_mass(((double.tryParse(order.totalConsumedKg) ?? 0) - order.packingFilledKg).toString(), l10n)}',
      confirmLabel: l10n.packFinish,
      cancelLabel: l10n.commonCancel,
    );
    if (!ok || !context.mounted) return;
  } else if (code == 'stop_production') {
    final values = await _stopDialog(context);
    if (values == null) return;
    data = {'category': values.$1, 'reason': values.$2};
  } else if (code == 'cancel') {
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.productionCancel,
      message: l10n.productionCancelConfirm,
      confirmLabel: l10n.productionCancel,
      cancelLabel: l10n.commonCancel,
      danger: true,
    );
    if (!confirmed || !context.mounted) return;
  } else if (code == 'complete') {
    final consumed = double.tryParse(order.totalConsumedKg) ?? 0;
    final loss = consumed - _outputKg(order);
    if (loss > consumed * 0.05 + 0.0000001) {
      final reason = await _singleTextDialog(
        context,
        title: l10n.prodLossReason,
        label: l10n.productionReason,
      );
      if (reason == null || reason.trim().isEmpty || !context.mounted) return;
      data = {'variance_reason': reason.trim()};
    }
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.productionComplete,
      message:
          '${l10n.productionCompleteConfirm}\n${l10n.prodInput}  ${_number(consumed)} ${l10n.bulkRawSaleKg}\n${l10n.prodOutput}  ${_number(_outputKg(order))} ${l10n.bulkRawSaleKg}\n${l10n.prodGap}  ${_number(loss)} ${l10n.bulkRawSaleKg}',
      confirmLabel: l10n.productionComplete,
      cancelLabel: l10n.commonCancel,
    );
    if (!confirmed || !context.mounted) return;
  } else if (code == 'abort') {
    final reason = await _singleTextDialog(
      context,
      title: l10n.productionAbort,
      label: l10n.productionReason,
    );
    if (reason == null) return;
    data = {'reason': reason};
  } else if (code == 'change_formula') {
    final values = await _formulaActionDialog(context, order.productId);
    if (values == null) return;
    data = {'formula': values.$1, 'reason': values.$2};
  } else if (code == 'receive_finished_batch' || code == 'receive_bulk') {
    final values = await _receiveOutput(context, order);
    if (values == null) return;
    data = values;
  }
  if (!context.mounted) return;
  final ok = await context.read<ProductionWorkflowCubit>().action(
    endpointAction,
    data: data,
  );
  if (ok && context.mounted) _success(context);
}

Future<void> _transferSiloAction(
  BuildContext context,
  ProductionWorkflowOrder order,
) async {
  final l10n = AppLocalizations.of(context)!;
  final cubit = context.read<ProductionWorkflowCubit>();
  if (order.silos.isEmpty) {
    PernitFeedback.warning(context, l10n.productionNoItems);
    return;
  }
  final source = await _showProductionSheet<ProductionSiloBalance>(
    title: l10n.productionTransferSilo,
    context: context,
    builder: (dialogContext) => _SourceSiloPicker(
      silos: order.silos
          .where((s) => (double.tryParse(s.availableQuantityKg) ?? 0) > 0)
          .toList(),
    ),
  );
  if (source == null || !context.mounted) return;
  final result = await showSiloTransferDialog(
    context,
    siloId: source.id,
    inputUnit: source.inputUnit,
    currentQuantityKg: double.tryParse(source.availableQuantityKg) ?? 0,
    searchSilos: (q) async =>
        (await cubit.searchSilos(q)).where((s) => s.id != source.id).toList(),
    submitting: false,
  );
  if (result == null || !context.mounted) return;
  final ok = await cubit.transferSilo(source.id, result);
  if (ok && context.mounted) _success(context);
}

Future<(String, String)?> _stopDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  var category = 'breakdown';
  final reason = TextEditingController();
  final result = await _showProductionSheet<(String, String)>(
    title: l10n.productionStop,
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: InputDecoration(labelText: l10n.productionStopCategory),
            items: [
              DropdownMenuItem(
                value: 'breakdown',
                child: Text(l10n.productionStopBreakdown),
              ),
              DropdownMenuItem(
                value: 'material_shortage',
                child: Text(l10n.productionStopMaterialShortage),
              ),
              DropdownMenuItem(
                value: 'maintenance',
                child: Text(l10n.productionStopMaintenance),
              ),
              DropdownMenuItem(
                value: 'operational',
                child: Text(l10n.productionStopOperational),
              ),
              DropdownMenuItem(
                value: 'quality_wait',
                child: Text(l10n.productionStopQualityWait),
              ),
              DropdownMenuItem(
                value: 'other',
                child: Text(l10n.productionStopOther),
              ),
            ],
            onChanged: (value) => setState(() => category = value ?? category),
          ),
          TextField(
            controller: reason,
            decoration: InputDecoration(labelText: l10n.productionReason),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (reason.text.trim().isNotEmpty) {
                Navigator.pop(dialogContext, (category, reason.text.trim()));
              }
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    ),
  );
  reason.dispose();
  return result;
}

Future<String?> _singleTextDialog(
  BuildContext context, {
  required String title,
  required String label,
}) async {
  final controller = TextEditingController();
  final result = await _showProductionSheet<String>(
    title: title,
    context: context,
    builder: (dialogContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(labelText: label),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            if (controller.text.trim().isNotEmpty) {
              Navigator.pop(dialogContext, controller.text.trim());
            }
          },
          child: Text(AppLocalizations.of(context)!.commonSave),
        ),
      ],
    ),
  );
  controller.dispose();
  return result;
}

Future<(int, String)?> _formulaActionDialog(
  BuildContext context,
  int productId,
) async {
  final cubit = context.read<ProductionWorkflowCubit>();
  final formulas = await cubit.search(
    ProductionWorkflowLookupType.formulas,
    '',
    productId: productId,
  );
  if (!context.mounted || formulas.isEmpty) return null;
  ProductionLookup selected = formulas.first;
  final reason = TextEditingController();
  final result = await _showProductionSheet<(int, String)>(
    title: AppLocalizations.of(context)!.productionChangeFormula,
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<ProductionLookup>(
            initialValue: selected,
            items: formulas
                .map(
                  (item) =>
                      DropdownMenuItem(value: item, child: Text(item.label)),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() => selected = value ?? selected),
          ),
          TextField(
            controller: reason,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.productionReason,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (reason.text.trim().isNotEmpty) {
                Navigator.pop(dialogContext, (selected.id, reason.text.trim()));
              }
            },
            child: Text(AppLocalizations.of(context)!.commonSave),
          ),
        ],
      ),
    ),
  );
  reason.dispose();
  return result;
}

Future<Map<String, dynamic>?> _receiveOutput(
  BuildContext context,
  ProductionWorkflowOrder order,
) async {
  final cubit = context.read<ProductionWorkflowCubit>();
  final l = AppLocalizations.of(context)!;
  final bulk = order.outputMode == 'bulk';
  final choices = bulk
      ? await cubit.search(
          ProductionWorkflowLookupType.warehouses,
          '',
          warehouseType: 'quarantine',
        )
      : await cubit.search(
          ProductionWorkflowLookupType.packageSpecs,
          '',
          productId: order.productId,
        );
  if (!context.mounted) return null;
  if (!bulk && choices.isEmpty) {
    PernitFeedback.warning(context, l.prodNoPacks);
    return null;
  }
  ProductionLookup? selected = bulk || choices.length != 1
      ? null
      : choices.first;
  final values = List.generate(3, (_) => TextEditingController());
  final result = await _showProductionSheet<Map<String, dynamic>>(
    context: context,
    title: bulk ? l.prodReceiveLoose : l.productionReceiveBatch,
    builder: (sheet) => StatefulBuilder(
      builder: (ctx, update) {
        String raw(int i) => values[i].text.trim();
        ErpDecimal? value(int i) =>
            ErpDecimal.tryParseLocalized(raw(i).isEmpty ? '0' : raw(i));
        final held = value(2)?.isPositive == true;
        final weight = double.tryParse(selected?.subtitle ?? '') ?? 0;
        final nominal = (double.tryParse(value(0)?.value ?? '') ?? 0) * weight;
        final actual = double.tryParse(value(1)?.value ?? '') ?? 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${order.productName}  •  ${order.warehouseName}'),
            const SizedBox(height: 12),
            if (!bulk || held)
              DropdownButtonFormField<ProductionLookup>(
                initialValue: selected,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: bulk ? l.prodHoldStore : l.productionPackageSpec,
                ),
                items: [
                  for (final c in choices)
                    DropdownMenuItem(
                      value: c,
                      child: Text(
                        bulk
                            ? c.label
                            : '${c.label} • ${c.subtitle} ${l.bulkRawSaleKg}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => update(() => selected = v),
              ),
            for (int i = 0; i < (bulk ? 3 : 2); i++)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextField(
                  controller: values[i],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => update(() {}),
                  decoration: InputDecoration(
                    labelText: bulk
                        ? [l.prodApproved, l.prodRejected, l.prodHold][i]
                        : i == 0
                        ? l.productionBagCount
                        : l.prodMeasured,
                    suffixText: bulk
                        ? l.ton
                        : i == 1
                        ? l.bulkRawSaleKg
                        : null,
                  ),
                ),
              ),
            if (!bulk)
              Text(
                '${l.prodNominal}  ${_number(nominal)} ${l.bulkRawSaleKg}   ${l.prodGap}  ${_number(actual > 0 ? actual - nominal : 0)} ${l.bulkRawSaleKg}',
              ),
            const SizedBox(height: 14),
            Text(l.prodCloseHint, style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 12),
            PernitButton(
              label: l.commonSave,
              onPressed: () {
                final valid = List.generate(
                  3,
                  value,
                ).every((v) => v != null && !v.isNegative);
                final count = int.tryParse(value(0)?.value ?? '') ?? 0;
                if (!valid ||
                    (bulk
                        ? (!List.generate(3, value).any((v) => v!.isPositive) ||
                              held && selected == null)
                        : (selected == null ||
                              count <= 0 ||
                              weight <= 0 ||
                              !nominal.isFinite ||
                              raw(1).isNotEmpty &&
                                  (actual <= 0 ||
                                      !actual.isFinite ||
                                      !RegExp(
                                        r'^\d{1,12}(?:\.\d{1,6})?$',
                                      ).hasMatch(value(1)!.value))))) {
                  PernitFeedback.warning(ctx, l.prodInvalid);
                  return;
                }
                Navigator.pop(
                  sheet,
                  bulk
                      ? <String, dynamic>{
                          'warehouse': order.warehouseId,
                          'accepted_quantity': value(0)!.value,
                          'rejected_quantity': value(1)!.value,
                          'quarantine_quantity': value(2)!.value,
                          if (held) 'quarantine_warehouse': selected!.id,
                        }
                      : <String, dynamic>{
                          'package_spec': selected!.id,
                          'bag_count': count,
                          if (raw(1).isNotEmpty)
                            'actual_weight_kg': value(1)!.value,
                        },
                );
              },
            ),
          ],
        );
      },
    ),
  );
  for (final v in values) {
    v.dispose();
  }
  return result;
}

WorkflowAction? _action(WorkflowInfo? workflow, String code) {
  for (final action in workflow?.availableActions ?? const <WorkflowAction>[]) {
    if (action.code == code) return action;
  }
  return null;
}

Widget _smallAction(
  BuildContext context,
  String label,
  IconData icon,
  VoidCallback? onPressed,
) => OutlinedButton.icon(
  onPressed: onPressed,
  icon: Icon(icon, size: 18),
  label: Text(label),
);

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: PernitColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              Text(
                subtitle,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

PernitStatusBadgeTone _tone(String status) => switch (status) {
  'completed' ||
  'accepted' ||
  'passed' ||
  'release' => PernitStatusBadgeTone.success,
  'cancelled' ||
  'aborted' ||
  'rejected' ||
  'failed' ||
  'invalid' => PernitStatusBadgeTone.danger,
  'planned' ||
  'reserved' ||
  'quality_hold' ||
  'partial_rejected' ||
  'accepted_with_follow_up' => PernitStatusBadgeTone.pending,
  _ => PernitStatusBadgeTone.neutral,
};

void _failure(BuildContext context, Failure failure) {
  PernitFeedback.error(
    context,
    FailureMessageLocalizer.messageForFailure(
      AppLocalizations.of(context)!,
      failure,
    ),
  );
}

void _success(BuildContext context) {
  PernitFeedback.success(
    context,
    AppLocalizations.of(context)!.productionActionSuccess,
  );
}

Widget _expiryAlert(AppLocalizations l10n) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 6),
  child: Row(
    children: [
      const Icon(
        Icons.warning_amber_rounded,
        color: PernitColors.danger,
        size: 20,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          l10n.productionExpired,
          style: const TextStyle(color: PernitColors.danger),
        ),
      ),
    ],
  ),
);

String _balanceText(ProductionSiloBalance silo, AppLocalizations l10n) => [
  if (silo.isShared) l10n.sharedSilo,
  ?silo.rawMaterialName,
  if (silo.isExpired) l10n.productionExpired,
  '${l10n.prodAvailable}  ${_mass(silo.availableQuantityKg, l10n)}',
  if (silo.physicalKg != silo.availableQuantityKg)
    '${l10n.prodPhysical} ${_mass(silo.physicalKg, l10n)}',
].join(' • ');
