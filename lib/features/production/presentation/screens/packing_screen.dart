part of '../production_workflow_presentation.dart';

sealed class PackingState extends Equatable {
  const PackingState();
}

final class PackingLoading extends PackingState {
  const PackingLoading();
  @override
  List<Object?> get props => [];
}

final class PackingReady extends PackingState {
  final PackingBoard board;
  const PackingReady(this.board);
  @override
  List<Object?> get props => [board];
}

final class PackingFailed extends PackingState {
  final Failure failure;
  const PackingFailed(this.failure);
  @override
  List<Object?> get props => [failure];
}

class PackingCubit extends SafeCubit<PackingState> {
  final LoadProductionWorkflowUseCase workflow;
  PackingCubit(this.workflow) : super(const PackingLoading());
  int version = 0;
  bool busy = false;
  Future<void> load() async {
    final seq = ++version;
    final result = await workflow.board();
    if (seq != version || isClosed) return;
    safeEmit(switch (result) {
      ApiSuccess(:final data) => PackingReady(data),
      ApiFailure(:final failure) => PackingFailed(failure),
    });
  }

  Future<ApiResult<List<PackingEvent>>> history(int id) => workflow.history(id);
  Future<List<ProductionLookup>> searchWarehouses(String query) async {
    final result = await workflow.searchLookups(
      ProductionWorkflowLookupType.warehouses,
      search: query,
    );
    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure() => const [],
    };
  }

  Future<ApiResult<bool>?> submit(
    int? id,
    String action,
    Map<String, dynamic> data,
  ) async {
    if (busy || isClosed) return null;
    busy = true;
    ++version;
    safeEmit(const PackingLoading());
    try {
      final result = await workflow.move(
        id,
        action,
        data,
        IdempotencyKeyFactory().startOperation().key,
      );
      await load();
      return result;
    } finally {
      busy = false;
    }
  }
}

class PackingScreen extends StatelessWidget {
  final ProductionWorkflowOrder? order;
  final bool readOnly;
  const PackingScreen({super.key, this.order, this.readOnly = false});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<PackingCubit>()..load(),
    child: _PackingView(order: order, readOnly: readOnly),
  );
}

class _PackingView extends StatelessWidget {
  final ProductionWorkflowOrder? order;
  final bool readOnly;
  const _PackingView({this.order, required this.readOnly});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<PackingCubit>();
    return BlocBuilder<PackingCubit, PackingState>(
      builder: (context, state) {
        final board = state is PackingReady ? state.board : null;
        final bins =
            board?.silos
                .where(
                  (s) => order == null || order!.warehouseId == s.warehouse,
                )
                .toList() ??
            [];
        if (order != null) {
          int priority(PackingBin s) =>
              s.layers.any((x) => x.orderId == order!.id)
              ? 0
              : s.productId == order!.productId
              ? 1
              : s.productId == null
              ? 2
              : 3;
          bins.sort((a, b) => priority(a).compareTo(priority(b)));
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(l.packTitle),
            actions: [
              if (!readOnly && board?.create == true)
                IconButton(
                  tooltip: l.packAdd,
                  onPressed: () => _newBin(context, board!),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              IconButton(
                tooltip: l.commonRetry,
                onPressed: state is PackingLoading ? null : cubit.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: state is PackingFailed
              ? Center(
                  child: TextButton(
                    onPressed: cubit.load,
                    child: Text(
                      FailureMessageLocalizer.messageForFailure(
                        l,
                        state.failure,
                      ),
                    ),
                  ),
                )
              : board == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 32),
                    itemCount: bins.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Column(
                          children: [
                            if (order != null)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.factory_outlined),
                                title: Text(order!.productName),
                                subtitle: Text(
                                  order!.displayOrderNo ?? order!.orderNo,
                                ),
                              ),
                            if (bins.isEmpty) ...[
                              const SizedBox(height: 80),
                              Text(l.packNone),
                              if (!readOnly && board.create)
                                TextButton.icon(
                                  onPressed: () => _newBin(context, board),
                                  icon: const Icon(Icons.add),
                                  label: Text(l.packAdd),
                                ),
                            ],
                          ],
                        );
                      }
                      final bin = bins[index - 1];
                      final orders = bin.eligible(
                        board.orders,
                        selected: order?.id,
                      );
                      final mismatch =
                          order != null &&
                          bin.productId != null &&
                          bin.productId != order!.productId;
                      final full = bin.kg >= bin.capacity - .000001;
                      final allowDraw =
                          board.draw &&
                          bin.kg > 0 &&
                          (order == null ||
                              bin.layers.any((x) => x.orderId == order!.id));
                      return Card(
                        color: PernitColors.surface,
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      bin.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  if (!readOnly &&
                                      hasPermission(
                                        Permissions.changePackingSilo,
                                      ))
                                    IconButton(
                                      key: ValueKey('resize-packing-${bin.id}'),
                                      tooltip: l.siloVisualCapacity,
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _resize(context, bin),
                                    ),
                                  Text(
                                    bin.code,
                                    textDirection: TextDirection.ltr,
                                    style: TextStyle(
                                      color: PernitColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                              Text(bin.warehouseName),
                              const SizedBox(height: 8),
                              SiloVisual.storage(
                                key: ValueKey((bin.id, bin.revision)),
                                material: bin.productId == null
                                    ? l.packEmpty
                                    : bin.product,
                                stockKg: bin.kg,
                                capacityKg: bin.capacity,
                                layersData: [
                                  for (final row in bin.layers)
                                    SiloStockLayer(
                                      id: row.id,
                                      silo: bin.id,
                                      sourceType: 'packing',
                                      receiptBatchCode: row.order,
                                      receivedQuantityKg: row.kg,
                                      availableQuantityKg: row.kg,
                                      isLegacy: false,
                                    ),
                                ],
                              ),
                              if (!readOnly) ...[
                                if (bin.layers.isNotEmpty)
                                  SizedBox(
                                    height: 44,
                                    child: ListView(
                                      scrollDirection: Axis.horizontal,
                                      children: [
                                        for (final row in bin.layers)
                                          TextButton.icon(
                                            icon: Icon(
                                              Icons.circle,
                                              size: 9,
                                              color: siloLayerColor(
                                                Theme.of(context).colorScheme,
                                                row.id,
                                              ),
                                            ),
                                            label: Text(
                                              '${row.order} • ${_tons(row.kg, l)}',
                                            ),
                                            onPressed: () => _openOrder(
                                              context,
                                              row.orderId,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                if (board.fill && (orders.isEmpty || full))
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      mismatch
                                          ? l.packMismatch
                                          : full
                                          ? l.packFull
                                          : board.orders.any(
                                              (o) =>
                                                  o.warehouse ==
                                                      bin.warehouse &&
                                                  o.productId ==
                                                      bin.productId &&
                                                  o.kg == 0,
                                            )
                                          ? l.packAllocated
                                          : l.packNoOrder,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (board.fill)
                                      Expanded(
                                        child: FilledButton.icon(
                                          key: ValueKey('fill-${bin.id}'),
                                          style: FilledButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                          ),
                                          onPressed: full || orders.isEmpty
                                              ? null
                                              : () => _move(
                                                  context,
                                                  bin,
                                                  board,
                                                  orders,
                                                  true,
                                                ),
                                          icon: const Icon(Icons.add, size: 18),
                                          label: Text(l.siloFill),
                                        ),
                                      ),
                                    if (board.draw) ...[
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: FilledButton.tonalIcon(
                                          key: ValueKey('draw-${bin.id}'),
                                          style: FilledButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                          ),
                                          onPressed: allowDraw
                                              ? () => _move(
                                                  context,
                                                  bin,
                                                  board,
                                                  orders,
                                                  false,
                                                )
                                              : null,
                                          icon: const Icon(
                                            Icons.south_rounded,
                                            size: 18,
                                          ),
                                          label: Text(l.packDraw),
                                        ),
                                      ),
                                    ],
                                    TextButton.icon(
                                      onPressed: () => _history(context, bin),
                                      label: Text(l.siloHistory),
                                      icon: const Icon(Icons.history, size: 18),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        );
      },
    );
  }

  Future<void> _openOrder(BuildContext context, int id) async {
    if (order?.id == id) {
      Navigator.pop(context);
      return;
    }
    await Navigator.pushNamed(
      context,
      Routes.productionOrderDetail,
      arguments: id,
    );
    if (context.mounted) {
      await context.read<PackingCubit>().load();
    }
  }

  Future<void> _history(BuildContext context, PackingBin bin) async {
    final l = AppLocalizations.of(context)!;
    final result = await context.read<PackingCubit>().history(bin.id);
    if (!context.mounted) return;
    if (result case ApiFailure(:final failure)) {
      PernitFeedback.error(
        context,
        FailureMessageLocalizer.messageForFailure(l, failure),
      );
      return;
    }
    final events = (result as ApiSuccess<List<PackingEvent>>).data;
    final id = await _showProductionSheet<int>(
      context: context,
      title: l.packHistory,
      builder: (ctx) => Column(
        children: [
          if (events.isEmpty) Text(l.packNoHistory),
          for (final e in events)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                e.kind == 'fill' ? Icons.add_circle_outline : Icons.south,
                color: e.kind == 'fill'
                    ? PernitColors.primary
                    : PernitColors.teal,
              ),
              title: Text(
                '${e.kind == "fill"
                    ? l.siloFill
                    : e.kind == "packed"
                    ? l.prodPacked
                    : l.prodLoose} • ${_tons(e.kg, l)}',
              ),
              subtitle: Text(
                '${e.order} • ${e.reference}\n${e.actor} • ${DateTime.tryParse(e.at)?.toLocal().toString().split(".").first ?? e.at}',
              ),
              onTap: () => Navigator.pop(ctx, e.orderId),
            ),
        ],
      ),
    );
    if (id != null && context.mounted) {
      await _openOrder(context, id);
    }
  }

  Future<void> _submit(
    BuildContext context,
    int? id,
    String action,
    Map<String, dynamic> data,
  ) async {
    final l = AppLocalizations.of(context)!;
    final result = await context.read<PackingCubit>().submit(id, action, data);
    if (!context.mounted || result == null) return;
    if (result case ApiFailure(:final failure)) {
      PernitFeedback.error(
        context,
        FailureMessageLocalizer.messageForFailure(l, failure),
      );
    } else {
      PernitFeedback.success(
        context,
        id == null ? l.rawStorageSiloSaved : l.packDone,
      );
    }
  }

  Future<void> _newBin(BuildContext context, PackingBoard board) async {
    final l = AppLocalizations.of(context)!;
    final fields = List.generate(3, (_) => TextEditingController());
    // The create request requires a finished-goods warehouse, but the
    // board payload may carry an empty `warehouses` list. The previous
    // auto-pick then left the warehouse null forever, so the sheet
    // always failed its own validation ("check quantity and required
    // fields") and the create request never left the app. Fall back to
    // the warehouses lookup endpoint and let the user pick explicitly.
    var warehouses = board.warehouses
        .map((w) => ProductionLookup(id: w.id, label: w.name))
        .toList(growable: false);
    if (warehouses.isEmpty) {
      warehouses = await context.read<PackingCubit>().searchWarehouses('');
    }
    if (!context.mounted) {
      for (final c in fields) {
        c.dispose();
      }
      return;
    }
    if (warehouses.isEmpty) {
      PernitFeedback.warning(context, l.productionNoItems);
      for (final c in fields) {
        c.dispose();
      }
      return;
    }
    ProductionLookup selected =
        warehouses.where((w) => w.label.contains('منتج تام')).firstOrNull ??
        warehouses.where((w) => w.id == order?.warehouseId).firstOrNull ??
        warehouses.first;
    final data = await _showProductionSheet<Map<String, dynamic>>(
      context: context,
      title: l.packAdd,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ProductionLookup>(
              initialValue: selected,
              isExpanded: true,
              decoration: InputDecoration(labelText: l.packWarehouse),
              items: [
                for (final w in warehouses)
                  DropdownMenuItem(
                    value: w,
                    child: Text(w.label, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => update(() => selected = v ?? selected),
            ),
            for (int i = 0; i < 3; i++)
              TextField(
                controller: fields[i],
                maxLength: i == 0
                    ? 48
                    : i == 1
                    ? 120
                    : null,
                keyboardType: i == 2
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: [l.siloCode, l.siloName, l.siloVisualCapacity][i],
                  suffixText: i == 2 ? l.ton : null,
                ),
              ),
            const SizedBox(height: 16),
            PernitButton(
              label: l.commonCreate,
              onPressed: () {
                final kg = _toKg(fields[2].text);
                if (fields.any((x) => x.text.trim().isEmpty) || kg == null) {
                  PernitFeedback.warning(ctx, l.prodInvalid);
                  return;
                }
                Navigator.pop(ctx, {
                  'code': fields[0].text.trim(),
                  'name': fields[1].text.trim(),
                  'warehouse': selected.id,
                  'capacity_kg': kg,
                });
              },
            ),
          ],
        ),
      ),
    );
    for (final c in fields) {
      c.dispose();
    }
    if (data != null && context.mounted) {
      await _submit(context, null, 'create', data);
    }
  }

  String? _toKg(String text) {
    final kg = ErpDecimal.tryParseLocalizedTonsAsKg(text)?.value;
    if (kg == null || kg.contains('.') && kg.split('.').last.length > 3) {
      return null;
    }
    return kg;
  }

  String _tons(double kg, AppLocalizations l) =>
      '${_number(kg / 1000)} ${l.ton}';
  Future<void> _resize(BuildContext context, PackingBin bin) async {
    final l = AppLocalizations.of(context)!;
    var input = (bin.capacity / 1000)
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    final value = await _showProductionSheet<String>(
      context: context,
      title: '${bin.name} • ${l.siloVisualCapacity}',
      builder: (ctx) => Column(
        children: [
          TextFormField(
            initialValue: input,
            onChanged: (v) => input = v,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.siloVisualCapacity,
              suffixText: l.ton,
              helperText: '≥ ${_tons(bin.kg, l)}',
            ),
          ),
          const SizedBox(height: 16),
          PernitButton(
            label: l.commonSave,
            onPressed: () {
              final kg = _toKg(input);
              if (kg == null ||
                  double.parse(kg) <= 0 ||
                  double.parse(kg) + 1e-7 < bin.kg) {
                PernitFeedback.warning(
                  ctx,
                  '${l.siloVisualCapacity} ≥ ${_tons(bin.kg, l)}',
                );
                return;
              }
              Navigator.pop(ctx, kg);
            },
          ),
        ],
      ),
    );
    if (value != null && context.mounted) {
      await _submit(context, bin.id, 'resize', {
        'revision': bin.revision,
        'capacity_kg': value,
      });
    }
  }

  Future<void> _move(
    BuildContext context,
    PackingBin bin,
    PackingBoard board,
    List<PackingOrder> orders,
    bool fill,
  ) async {
    final l = AppLocalizations.of(context)!;
    PackingOrder? source = orders.length == 1 ? orders.first : null;
    final specs = {
      for (final item in board.specs)
        if (item.productId == bin.productId &&
            ErpDecimal.tryParse(item.kg)?.isPositive == true &&
            double.tryParse(item.kg)?.isFinite == true)
          item.id: item,
    }.values.toList();
    PackingSpec? spec = specs.length == 1 ? specs.first : null;
    bool packed = false;
    final input = TextEditingController();
    final result = await _showProductionSheet<Map<String, dynamic>>(
      context: context,
      title: '${fill ? l.siloFill : l.packDraw} • ${bin.name}',
      builder: (sheet) => StatefulBuilder(
        builder: (ctx, update) {
          final count =
              int.tryParse(
                ErpDecimal.tryParseLocalized(input.text)?.value ?? '',
              ) ??
              0;
          final kgText = _toKg(input.text);
          final kg = packed
              ? count * (double.tryParse(spec?.kg ?? '') ?? 0.0)
              : double.tryParse(kgText ?? '') ?? 0.0;
          final after = bin.kg + (fill ? kg : -kg);
          final valid =
              kg.isFinite &&
              kg > 0 &&
              after >= -.000001 &&
              after <= bin.capacity + .000001 &&
              (!fill || source != null && kg <= source!.kg + .000001);
          final product = fill ? source?.product ?? '' : bin.product;
          double remaining = kg;
          final fifo = <String>[];
          if (!fill) {
            for (final layer in bin.layers) {
              if (remaining <= .000001) break;
              final part = remaining > layer.kg ? layer.kg : remaining;
              fifo.add('${layer.order}   •   ${_tons(part, l)}');
              remaining -= part;
            }
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (fill) ...[
                Text('${l.packSpace}   ${_tons(bin.capacity - bin.kg, l)}'),
                const SizedBox(height: 12),
                DropdownButtonFormField<PackingOrder>(
                  isExpanded: true,
                  initialValue: source,
                  decoration: InputDecoration(
                    labelText: l.productionOrdersTitle,
                  ),
                  items: [
                    for (final o in orders)
                      DropdownMenuItem(
                        value: o,
                        child: Text(
                          '${o.label} • ${o.product} • ${o.line}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => update(() => source = v),
                ),
                if (source != null)
                  TextButton(
                    onPressed: () => update(() {
                      input.text = _number(
                        (source!.kg < bin.capacity - bin.kg
                                ? source!.kg
                                : bin.capacity - bin.kg) /
                            1000,
                      );
                    }),
                    child: Text('${l.packAvailable}  ${_tons(source!.kg, l)}'),
                  ),
              ] else ...[
                Text('${bin.product} • ${_tons(bin.kg, l)}'),
                const SizedBox(height: 12),
                PernitSegmentedControl<bool>(
                  items: [
                    PernitSegmentedControlItem(
                      value: false,
                      icon: Icons.grain_outlined,
                      label: l.prodLoose,
                    ),
                    PernitSegmentedControlItem(
                      value: true,
                      icon: Icons.inventory_2_outlined,
                      label: l.prodPacked,
                    ),
                  ],
                  value: packed,
                  onChanged: (v) => update(() {
                    packed = v;
                    input.clear();
                  }),
                ),
                const SizedBox(height: 12),
                if (packed && specs.isEmpty) Text(l.packNoSpec),
                if (packed && specs.isNotEmpty)
                  DropdownButtonFormField<PackingSpec>(
                    isExpanded: true,
                    initialValue: spec,
                    decoration: InputDecoration(labelText: l.packWeight),
                    items: [
                      for (final p in specs)
                        DropdownMenuItem(
                          value: p,
                          child: Text(
                            '${p.name} • ${_number(double.parse(p.kg))} ${l.bulkRawSaleKg}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => update(() => spec = v),
                  ),
              ],
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('packing-amount'),
                controller: input,
                keyboardType: TextInputType.numberWithOptions(decimal: !packed),
                onChanged: (_) => update(() {}),
                decoration: InputDecoration(
                  labelText: packed ? l.productionBagCount : l.packQuantity,
                  suffixText: packed ? null : l.ton,
                  errorText:
                      input.text.isNotEmpty &&
                          !valid &&
                          (!packed || spec != null)
                      ? l.packInvalid
                      : null,
                  errorMaxLines: 3,
                ),
              ),
              if (!fill)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(packed ? l.packQC : l.packBulk),
                ),
              if (valid) ...[
                const SizedBox(height: 10),
                Text('${l.packAfter}  ${_tons(after.abs(), l)}'),
                if (packed) Text('${l.prodPacked}  ${_tons(kg, l)}'),
                if (fifo.isNotEmpty) Text('${l.packFifo}\n${fifo.join("\n")}'),
              ],
              const SizedBox(height: 18),
              PernitButton(
                label: l.commonConfirm,
                onPressed: !valid
                    ? null
                    : () async {
                        final ok = await _confirmPacking(
                          context: ctx,
                          title: l.packCheck,
                          message: [
                            '${bin.name} • ${bin.code}',
                            product,
                            if (fill) '${source!.label} • ${source!.line}',
                            '${fill
                                ? l.siloFill
                                : packed
                                ? l.prodPacked
                                : l.prodLoose}   ${_tons(kg, l)}',
                            if (packed)
                              '${l.productionBagCount}  $count × ${_number(double.parse(spec!.kg))} ${l.bulkRawSaleKg}',
                            ...fifo,
                            '${l.packAfter}  ${_tons(after.abs(), l)}',
                          ].join('\n'),
                          confirmLabel: l.commonConfirm,
                          cancelLabel: l.commonCancel,
                        );
                        if (ok && sheet.mounted) {
                          Navigator.pop(sheet, <String, dynamic>{
                            'revision': bin.revision,
                            'confirmed': true,
                            'product_id': fill
                                ? source!.productId
                                : bin.productId,
                            if (fill)
                              'order_id': source!.id
                            else
                              'mode': packed ? 'packed' : 'bulk',
                            if (packed) ...{
                              'count': count,
                              'package_id': spec!.id,
                              'package_kg': spec!.kg,
                            } else
                              'quantity_kg': kgText,
                          });
                        }
                      },
              ),
            ],
          );
        },
      ),
    );
    input.dispose();
    if (result != null && context.mounted) {
      await _submit(context, bin.id, fill ? 'fill' : 'discharge', result);
    }
  }
}

Future<bool> _confirmPacking({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  return await _showProductionSheet<bool>(
        context: context,
        title: title,
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(height: 1.8),
            ),
            const SizedBox(height: 16),
            PernitButton(
              key: const ValueKey('packing-commit'),
              label: confirmLabel,
              onPressed: () => Navigator.pop(ctx, true),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(cancelLabel),
            ),
          ],
        ),
      ) ??
      false;
}
