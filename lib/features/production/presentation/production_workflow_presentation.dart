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
import 'silo_mass_formatter.dart';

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
  }) async {
    final result = await _repository.searchLookups(
      type,
      search: query,
      productId: productId,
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
                label: '${silo.code} — ${silo.name}',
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
    if (order == null) return false;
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
  String _outputMode = 'packed';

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
                  items: const [
                    DropdownMenuItem(value: 'kg', child: Text('kg')),
                    DropdownMenuItem(value: 'ton', child: Text('ton')),
                  ],
                  onChanged: (value) => setState(() => _unit = value ?? 'kg'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _outputMode,
              decoration: const InputDecoration(
                labelText: 'Output Mode / نوع المخرج',
              ),
              items: const [
                DropdownMenuItem(
                  value: 'packed',
                  child: Text('Packed (مُعبأ)'),
                ),
                DropdownMenuItem(value: 'bulk', child: Text('Bulk (صب)')),
              ],
              onChanged: (value) =>
                  setState(() => _outputMode = value ?? 'packed'),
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
      plannedQuantity: _quantity.text,
      plannedUnit: _unit,
      outputMode: _outputMode,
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
  int productionLine,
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
          body: RefreshIndicator(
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
                const SizedBox(height: 18),
                _SectionHeader(
                  icon: Icons.list_alt_rounded,
                  title: l10n.productionRequirements,
                  subtitle: l10n.productionRequirementsSubtitle,
                ),
                if (materials.isEmpty)
                  PernitInlineEmpty(
                    icon: Icons.list_alt_rounded,
                    message: l10n.productionNoItems,
                  )
                else ...[
                  const SizedBox(height: 8),
                  ...materials.map(
                    (requirement) => _RequirementCard(
                      order: order,
                      requirement: requirement,
                      workflow: state.workflow,
                      siloTarget: siloTarget,
                    ),
                  ),
                ],
                if (target == null) ...[
                  const SizedBox(height: 16),
                  _SectionHeader(
                    icon: Icons.storage_rounded,
                    title: l10n.productionSiloBalances,
                    subtitle: l10n.productionSiloBalancesSubtitle,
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
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          l10n.productionSiloBalance(silo.availableQuantityKg),
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        tileColor: PernitColors.surface,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductionSiloDetailScreen(siloId: silo.id),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                ],
                if (siloTarget == null) ...[
                  _BatchesSection(order: order),
                  const SizedBox(height: 18),
                  _HistorySection(order: order),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _OrderSummary({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.productName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                PernitStatusBadge(
                  label: order.status,
                  tone: _tone(order.status),
                  minWidth: 0,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('${order.formulaName} • ${order.productionLineName}'),
            Text(
              '${l10n.productionPlannedQuantity}: ${order.plannedQuantityKg} kg',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                Text(l10n.productionDeliveredTotal(order.totalDeliveredKg)),
                Text(l10n.productionConsumedTotal(order.totalConsumedKg)),
                Text(l10n.productionRuntimeStatus(order.runtimeStatus)),
              ],
            ),
            const SizedBox(height: 10),
            _ProgressBar(order: order),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _ProgressBar({required this.order});

  @override
  Widget build(BuildContext context) {
    final planned = double.tryParse(order.plannedQuantityKg) ?? 1;
    final consumed = double.tryParse(order.totalConsumedKg) ?? 0;
    final progress = (consumed / planned).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: PernitColors.borderMuted,
        ),
        const SizedBox(height: 4),
        Text(
          '${order.totalConsumedKg} / ${order.plannedQuantityKg} kg',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(requirement.rawMaterialName),
            Text(
              target == null
                  ? l10n.productionRequirementQuantity(
                      requirement.requiredQuantityKg,
                    )
                  : l10n.siloRequiredTons(
                      formatSiloTonsFromKgText(requirement.requiredQuantityKg),
                    ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (target == null)
                  _smallAction(
                    context,
                    l10n.productionCheckAvailability,
                    Icons.fact_check_outlined,
                    () => _checkAvailability(context, order, requirement),
                  ),
                if (target?.action != SiloOrderAction.fill)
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
            if (target != null && !canChooseSilo) Text(l10n.productionNoSilos),
            if (target?.action != SiloOrderAction.fill &&
                consume != null &&
                !consume.allowed &&
                consume.blockers.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  FailureMessageLocalizer.messageForServerCode(
                        l10n,
                        consume.blockers.first.code,
                      ) ??
                      consume.blockers.first.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ),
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
      ('complete', l10n.productionComplete, Icons.task_alt_rounded, 'complete'),
      ('cancel', l10n.productionCancel, Icons.cancel_outlined, 'cancel'),
      ('abort', l10n.productionAbort, Icons.warning_amber_rounded, 'abort'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 12,
      children: [
        ...definitions.expand((definition) {
          final action = _action(workflow, definition.$1);
          final chip = ActionChip(
            avatar: Icon(definition.$3, size: 18),
            label: Text(definition.$2),
            onPressed: action?.allowed == true
                ? () => _runWorkflowAction(
                    context,
                    order,
                    definition.$1,
                    definition.$4,
                  )
                : null,
          );
          if (action != null && !action.allowed && action.blockers.isNotEmpty) {
            return [
              chip,
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  action.blockers.first.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PernitColors.textMuted,
                  ),
                ),
              ),
            ];
          }
          return [chip];
        }),
        ActionChip(
          avatar: const Icon(Icons.swap_horiz_rounded, size: 18),
          label: Text(l10n.productionTransferSilo),
          onPressed: () => _transferSiloAction(context, order),
        ),
      ],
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
        _SectionHeader(
          icon: Icons.inventory_rounded,
          title: l10n.productionBatches,
          subtitle: l10n.productionBatchesSubtitle,
        ),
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
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('${batch.bagCount} ${l10n.productionBagCount}'),
              trailing: PernitStatusBadge(
                label: _qcLabel(batch.qcStatus),
                tone: _tone(batch.qcStatus),
                minWidth: 0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              tileColor: PernitColors.surface,
              onTap: () => Navigator.pushNamed(
                context,
                Routes.productQualityWorkspace,
                arguments: order.id,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HistorySection extends StatelessWidget {
  final ProductionWorkflowOrder order;
  const _HistorySection({required this.order});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          icon: Icons.move_to_inbox_outlined,
          title: l10n.productionDeliveries,
          subtitle: l10n.productionDeliveriesSubtitle,
        ),
        if (order.deliveries.isEmpty)
          PernitInlineEmpty(
            icon: Icons.move_to_inbox_outlined,
            message: l10n.productionNoDeliveries,
          )
        else ...[
          const SizedBox(height: 8),
          ...order.deliveries.map(
            (item) => ListTile(
              leading: Icon(
                item.varianceWarning
                    ? Icons.warning_amber_rounded
                    : Icons.move_to_inbox_outlined,
              ),
              title: Text(item.sourceLabel),
              subtitle: Text('${item.deliveredQuantityKg} kg'),
            ),
          ),
        ],
        const SizedBox(height: 16),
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
              subtitle: Text('${item.consumedQuantityKg} kg'),
              trailing: item.isReversal
                  ? null
                  : IconButton(
                      tooltip: l10n.productionReverseAction,
                      onPressed: () => _reverseDialog(context, item),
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
              title: Text(item.category),
              subtitle: Text(item.reason),
              trailing: item.endedAt != null
                  ? Text(
                      item.durationSeconds != null
                          ? '${item.durationSeconds! ~/ 60}${l10n.productionMinutesShort}'
                          : '',
                    )
                  : Text(l10n.productionRunning),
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
    return SimpleDialog(
      title: Text(l10n.productionTransferSilo),
      children: silos
          .map(
            (silo) => ListTile(
              title: Text('${silo.code} — ${silo.name}'),
              subtitle: Text(
                l10n.productionSiloBalance(silo.availableQuantityKg),
              ),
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
    backgroundColor: Colors.white,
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
  ProductionSilo silo,
) async {
  final l10n = AppLocalizations.of(context)!;
  final materialId = silo.currentRawMaterial;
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
          label: silo.rawMaterialName ?? l10n.bulkRawSaleMaterial,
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
    final sources = (result as ApiSuccess<List<EligibleMaterialSource>>).data;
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

Future<void> _consumptionDialog(
  BuildContext context,
  ProductionWorkflowOrder order,
  ProductionRequirement requirement,
  List<ProductionSiloBalance> silos,
) async {
  final l10n = AppLocalizations.of(context)!;
  final quantity = TextEditingController();
  ProductionSiloBalance? silo = silos.firstOrNull;
  var unit = 'kg';
  final result = await _showProductionSheet<MaterialConsumptionDraft>(
    context: context,
    title: l10n.productionConsumptionAction,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setState) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.productionSiloFifoConsumption),
          const SizedBox(height: 12),
          DropdownButtonFormField<ProductionSiloBalance>(
            initialValue: silo,
            decoration: InputDecoration(
              labelText: l10n.productionDestinationSilo,
            ),
            items: silos
                .map(
                  (item) =>
                      DropdownMenuItem(value: item, child: Text(item.name)),
                )
                .toList(growable: false),
            onChanged: silos.length == 1
                ? null
                : (value) => setState(() => silo = value),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: quantity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.productionQuantity),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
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
              if (draft.isValid) Navigator.pop(sheetContext, draft);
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
          decoration: InputDecoration(labelText: l10n.productionQuantity),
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
      quantity: quantity.text,
      unit: 'kg',
      reason: reason.text,
    );
    if (ok && context.mounted) _success(context);
  }
  quantity.dispose();
  reason.dispose();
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
  final _weight = TextEditingController();
  final _bags = TextEditingController();
  XFile? _image;

  @override
  void initState() {
    super.initState();
    _source = widget.sources.first;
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
                        source.label,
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
              const SizedBox(height: 6),
              Text(
                l10n.siloAvailableTons(
                  formatSiloTonsFromKgText(_source.availableQuantityKg),
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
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
                    child: Text(l10n.ton),
                  ),
                  prefixIcon: const Icon(Icons.scale_outlined),
                ),
              ),
              if (!_source.isBulk)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.productionScaleImage),
                  subtitle: Text(
                    _image?.name ?? l10n.productionSelectScaleImage,
                  ),
                  trailing: const Icon(Icons.camera_alt_outlined),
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
      unit: 'ton',
      bagCount: isRework ? int.tryParse(_bags.text) : null,
      actualQuantity: isRework ? quantity : null,
      weightImagePath: _image?.path,
    );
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
  if (code == 'stop_production') {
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
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.productionComplete,
      message: l10n.productionCompleteConfirm,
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
  } else if (code == 'receive_finished_batch') {
    final values = await _receiveBatchDialog(context, order.productId);
    if (values == null) return;
    data = {'package_spec': values.$1, 'bag_count': values.$2};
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
  final source = await showDialog<ProductionSiloBalance>(
    context: context,
    builder: (dialogContext) => _SourceSiloPicker(silos: order.silos),
  );
  if (source == null || !context.mounted) return;
  final result = await showSiloTransferDialog(
    context,
    siloId: source.id,
    currentQuantityKg: double.tryParse(source.availableQuantityKg) ?? 0,
    searchSilos: (q) => cubit.searchSilos(q),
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
  final result = await showDialog<(String, String)>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(l10n.productionStop),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: InputDecoration(
                labelText: l10n.productionStopCategory,
              ),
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
              onChanged: (value) =>
                  setState(() => category = value ?? category),
            ),
            TextField(
              controller: reason,
              decoration: InputDecoration(labelText: l10n.productionReason),
            ),
          ],
        ),
        actions: [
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
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
      actions: [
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
  final result = await showDialog<(int, String)>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.productionChangeFormula),
        content: Column(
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
              onChanged: (value) =>
                  setState(() => selected = value ?? selected),
            ),
            TextField(
              controller: reason,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.productionReason,
              ),
            ),
          ],
        ),
        actions: [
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

Future<(int, int)?> _receiveBatchDialog(
  BuildContext context,
  int productId,
) async {
  final cubit = context.read<ProductionWorkflowCubit>();
  final packages = await cubit.search(
    ProductionWorkflowLookupType.packageSpecs,
    '',
    productId: productId,
  );
  if (!context.mounted || packages.isEmpty) return null;
  ProductionLookup selected = packages.first;
  final bags = TextEditingController();
  final result = await showDialog<(int, int)>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.productionReceiveBatch),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<ProductionLookup>(
              initialValue: selected,
              items: packages
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)),
                  )
                  .toList(growable: false),
              onChanged: (value) =>
                  setState(() => selected = value ?? selected),
            ),
            TextField(
              controller: bags,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.productionBagCount,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              final count = int.tryParse(bags.text) ?? 0;
              if (count > 0) Navigator.pop(dialogContext, (selected.id, count));
            },
            child: Text(AppLocalizations.of(context)!.commonSave),
          ),
        ],
      ),
    ),
  );
  bags.dispose();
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

String _qcLabel(String status) => switch (status) {
  'quality_hold' => 'Quality Hold',
  'accepted_with_follow_up' => 'Accepted (Follow-up)',
  'partial_rejected' => 'Partially Rejected',
  _ =>
    status
        .split('_')
        .map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' '),
};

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
