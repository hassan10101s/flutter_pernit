part of 'production_quality_screen.dart';

bool _running(ProductionOrderLookup order) =>
    const {'in_progress', 'partially_completed'}.contains(order.status);

class _SampleQueue extends StatefulWidget {
  const _SampleQueue();
  @override
  State<_SampleQueue> createState() => _SampleQueueState();
}

class _SampleQueueState extends State<_SampleQueue> {
  int section = 0;
  int tab = 0;
  bool history = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<ProductionQualityCubit>();
    return BlocConsumer<ProductionQualityCubit, ProductionQualityState>(
      listener: (context, s) {
        if (s.failure != null && ModalRoute.of(context)?.isCurrent == true) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l, s.failure!),
          );
        }
      },
      builder: (context, s) {
        if (s is ProductionQualityInitial ||
            s is ProductionQualityLoading &&
                s.samples.isEmpty &&
                s.productionBatches.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        final busy =
            s is ProductionQualityCreating ||
            s is ProductionQualityLoading ||
            s.isLoadingSamples;
        final orders = s.productionOrders.where(_running).toList();
        final active = <int, List<ProductionLabSample>>{};
        final batchSamples = <int, ProductionLabSample>{};
        for (final sample in s.samples) {
          if (sample.status == 'invalidated') continue;
          if (sample.isLineSample) {
            (active[sample.productionOrderId] ??= []).add(sample);
          }
          if (sample.finishedGoodsBatchId case final id?) {
            batchSamples.putIfAbsent(id, () => sample);
          }
        }
        final cards = <Widget>[];
        if (history) {
          for (final sample in s.samples.where(
            (e) => tab == 1 ? e.isLineSample : !e.isLineSample,
          )) {
            cards.add(
              _ProductionSteps(
                sample: sample,
                key: ValueKey('sample-${sample.id}'),
              ),
            );
          }
        } else if (tab == 0) {
          for (final b in s.productionBatches) {
            cards.add(
              _ProductionSteps(
                batch: b,
                sample: batchSamples[b.id],
                key: ValueKey('batch-${b.id}'),
              ),
            );
          }
        } else {
          for (final o in orders) {
            final samples = active[o.id] ?? const <ProductionLabSample>[];
            final first = samples
                .where((sample) => sample.status == 'pending')
                .firstOrNull;
            cards.add(
              _ProductionSteps(
                order: o,
                sample: first,
                key: ValueKey('order-${o.id}'),
              ),
            );
            for (final sample in samples.where(
              (sample) => sample.id != first?.id,
            )) {
              cards.add(
                _ProductionSteps(
                  order: o,
                  sample: sample,
                  key: ValueKey('line-${sample.id}'),
                ),
              );
            }
          }
        }
        return ColoredBox(
          color: PernitColors.background,
          child: Column(
            children: [
              if (section != 0)
                Expanded(
                  child: _ReviewQueue(
                    key: ValueKey(section),
                    differences: section == 2,
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: PernitSegmentedControl<int>(
                    value: tab,
                    onChanged: (i) => setState(() {
                      tab = i;
                      history = false;
                    }),
                    items: [
                      PernitSegmentedControlItem(
                        value: 0,
                        icon: Icons.inventory_2_outlined,
                        label: l.packQualityQueue,
                        badgeCount: s.productionBatches.length,
                      ),
                      PernitSegmentedControlItem(
                        value: 1,
                        icon: Icons.precision_manufacturing_outlined,
                        label: l.lineSamples,
                        badgeCount: orders.length,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        key: const ValueKey('sample-history'),
                        onPressed: busy
                            ? null
                            : () => setState(() => history = !history),
                        icon: Icon(history ? Icons.arrow_back : Icons.history),
                        label: Text(
                          history
                              ? (tab == 0 ? l.packQualityQueue : l.lineSamples)
                              : l.qualityRecords,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('quality-archive'),
                      tooltip: l.prodQualityChecksTab,
                      icon: const Icon(Icons.fact_check_outlined),
                      onPressed: busy
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => Scaffold(
                                    appBar: AppBar(
                                      title: Text(l.qualityRecords),
                                    ),
                                    body: BlocProvider.value(
                                      value: cubit,
                                      child: const _ProductionQualityView(),
                                    ),
                                  ),
                                ),
                              );
                              if (context.mounted) await cubit.loadAll();
                            },
                    ),
                    IconButton(
                      tooltip: l.rawWorkflowRefresh,
                      onPressed: busy ? null : cubit.loadAll,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                if (busy) const LinearProgressIndicator(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: cubit.loadAll,
                    child: ListView(
                      key: ValueKey('queue-$tab-$history'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      scrollCacheExtent: const ScrollCacheExtent.pixels(1200),
                      children: [
                        if (cards.isEmpty && !busy)
                          _EmptyState(
                            message: history
                                ? l.prodQualitySamplesEmpty
                                : tab == 0
                                ? l.packQualityEmpty
                                : l.prodQualityNoOrdersNeedSample,
                          ),
                        for (final card in cards)
                          Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: AbsorbPointer(absorbing: busy, child: card),
                          ),
                        if (s.samplesHasMore)
                          TextButton(
                            onPressed: busy ? null : cubit.loadMoreSamples,
                            child: Text(l.rawWorkflowLoadMore),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              PernitBottomSegmentedBar(
                selectedIndex: section,
                onSelected: (i) => setState(() {
                  section = i;
                }),
                items: [
                  PernitBottomSegmentedBarItem(
                    icon: Icons.factory_outlined,
                    label: l.qProduction,
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.lock_outline,
                    label: l.qHeld,
                  ),
                  PernitBottomSegmentedBarItem(
                    icon: Icons.balance_outlined,
                    label: l.qDifferences,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductionSteps extends StatelessWidget {
  final ProductionLabSample? sample;
  final ProductionQualityBatch? batch;
  final ProductionOrderLookup? order;
  const _ProductionSteps({super.key, this.sample, this.batch, this.order});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final c = context.read<ProductionQualityCubit>();
    final x = sample;
    final b = batch;
    final line = order != null || x?.isLineSample == true;
    final orderId = b?.productionOrderId ?? order?.id ?? x!.productionOrderId;
    final batchId = b?.id ?? x?.finishedGoodsBatchId;
    final taken =
        x != null ||
        b?.sampleStatus == 'completed' ||
        b?.sampleStatus == 'pending';
    final done = x?.status == 'completed' || b?.sampleStatus == 'completed';
    final invalid = x?.status == 'invalidated';
    final result = x?.events['analysis'];
    final decision = x?.events['decision'];
    final hasResult = result != null || done;
    final events = x?.events ?? const <String, ProductionEvent>{};
    final orderCode =
        order?.orderNo ??
        b?.productionOrderCode ??
        x?.productionOrderCode ??
        '#$orderId';
    final title = b?.batchCode ?? x?.batchCode ?? orderCode;
    final steps = <String, WorkflowStep>{
      'sample': WorkflowStep(
        completed: taken,
        at: events['sample']?.at ?? x?.takenAt,
        actorName: events['sample']?.by ?? x?.takenByName,
      ),
      'laboratory_tests': WorkflowStep(
        completed: hasResult,
        at: result?.at,
        actorName: result?.by,
      ),
      'analysis_complete': WorkflowStep(
        completed: done,
        at: events['complete']?.at,
        actorName: events['complete']?.by,
      ),
      if (!line)
        'quality_acceptance': WorkflowStep(
          completed: decision != null,
          at: decision?.at,
          actorName: decision?.by,
        ),
    };
    final actions = <String, VoidCallback>{};
    if (!taken && _hasPermission(Permissions.addLabSampleOfProduct)) {
      actions['sample'] = () => c.createSample(
        productionOrderId: orderId,
        finishedGoodsBatchId: batchId,
      );
    }
    if (x != null) {
      actions['sample'] = () => _sampleInfo(context, x);
      if (hasResult) {
        actions['laboratory_tests'] = () => _reviewSample(context, x);
      } else if (!invalid && _canMeasure()) {
        actions['laboratory_tests'] = () =>
            _showProductionResultSheet(context, initialSample: x);
      }
      if (done) {
        actions['analysis_complete'] = () => _reviewSample(context, x);
      } else if (!invalid &&
          hasResult &&
          _hasPermission(Permissions.changeLabSampleOfProduct)) {
        actions['analysis_complete'] = () => _approveAnalysis(context, x);
      }
    }
    if (!line &&
        done &&
        batchId != null &&
        _hasPermission(Permissions.viewProductQualityDecision)) {
      actions['quality_acceptance'] = () async {
        await Navigator.pushNamed(
          context,
          Routes.productQualityWorkspace,
          arguments: (orderId, batchId),
        );
        if (context.mounted) await c.loadAll();
      };
    }
    final (code, label) = !taken
        ? ('sample', line ? l.newLineSample : l.prodQualityCreateSample)
        : !hasResult
        ? ('laboratory_tests', l.prodQualityCreateResult)
        : !done
        ? ('analysis_complete', l.prodQualityCompleteSample)
        : line
        ? ('laboratory_tests', l.reviewResults)
        : ('quality_acceptance', l.qualityOpenWorkspace);
    return PernitWorkflowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          Text(
            [
              if (!line) orderCode,
              b?.productName ?? x?.productName,
              order?.lineName ?? x?.lineName,
              if (b != null) l.prodQualityBatchBags('${b.totalBags}'),
              if (x != null) l.prodQualitySampleLabel(x.id),
            ].whereType<String>().join(' • '),
          ),
          if (invalid)
            Text(
              [
                l.prodQualityStatusInvalid,
                events['invalidated']?.by,
                events['invalidated']?.at.toLocal().toString().split('.').first,
              ].whereType<String>().join(' • '),
            ),
          if (decision != null)
            Text(
              [
                switch (decision.decision) {
                  'accepted' => l.qualityDecisionAccepted,
                  'partial_rejected' => l.qualityDecisionPartial,
                  _ => l.qualityDecisionRejected,
                },
                switch (decision.disposition) {
                  'hold' => l.qualityDispositionHold,
                  'rework' => l.qualityDispositionRework,
                  'repack' => l.qualityDispositionRepack,
                  'waste_sale' => l.qualityDispositionWaste,
                  _ => null,
                },
              ].whereType<String>().join(' • '),
            ),
          const Divider(height: 24),
          PernitWorkflowSteps(
            workflow: WorkflowInfo(
              status: invalid ? 'rejected' : '',
              progressPercent: '',
              steps: steps,
              availableActions: const [],
              blockers: const [],
            ),
            details: {
              if (decision != null)
                'quality_acceptance': switch (decision.decision) {
                  'accepted' => l.qualityDecisionAccepted,
                  'partial_rejected' => l.qualityDecisionPartial,
                  _ => l.qualityDecisionRejected,
                },
            },
            stages: steps.keys.toList(),
            tappableStepCodes: actions.keys.toSet(),
            onStepTap: (key) => actions[key]?.call(),
          ),
          if (!invalid && actions.containsKey(code)) ...[
            SizedBox(height: 10.h),
            PernitButton(label: label, onPressed: actions[code]),
          ],
          if (!invalid && !done && hasResult && x != null)
            TextButton(
              onPressed: actions['laboratory_tests'],
              child: Text(l.reviewResults),
            ),
          if (taken && x == null && !done)
            TextButton(
              onPressed: c.state.samplesHasMore ? c.loadMoreSamples : c.loadAll,
              child: Text(
                c.state.samplesHasMore
                    ? l.rawWorkflowLoadMore
                    : l.rawWorkflowRefresh,
              ),
            ),
        ],
      ),
    );
  }
}

bool _canMeasure() =>
    _hasPermission(Permissions.addLabResultProduct) ||
    _hasPermission(Permissions.addPhysicalLabResultProduct);

Future<void> _approveAnalysis(
  BuildContext context,
  ProductionLabSample sample,
) async {
  final l = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.prodQualityCompleteSample),
      content: Text(
        [
          sample.batchCode ?? sample.productionOrderCode,
          l.prodQualitySampleLabel(sample.id),
          l.analysisLockNotice,
        ].whereType<String>().join('\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.analysisApproval),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await context.read<ProductionQualityCubit>().completeSample(sample.id);
  }
}

Future<void> _sampleInfo(
  BuildContext context,
  ProductionLabSample sample,
) async {
  final l = AppLocalizations.of(context)!;
  final canInvalidate =
      sample.status == 'pending' &&
      _hasPermission(Permissions.changeLabSampleOfProduct);
  final invalid = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.prodQualitySampleLabel(sample.id)),
      content: Text(
        [
          sample.isLineSample ? l.lineSamples : l.packQualityQueue,
          sample.productionOrderCode,
          sample.lineName,
          sample.batchCode,
          sample.events['sample']?.by ?? sample.takenByName,
          (sample.events['sample']?.at ?? sample.takenAt)
              ?.toLocal()
              .toString()
              .split('.')
              .first,
        ].whereType<String>().join('\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
        ),
        if (canInvalidate)
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.replaceSample),
          ),
      ],
    ),
  );
  if (invalid != true || !context.mounted) return;
  final ok = await _editValue(
    context,
    l.sampleReason,
    '',
    (reason) => ProductionSampleActions(sl()).invalidate(sample.id, reason),
  );
  if (ok && context.mounted) {
    await context.read<ProductionQualityCubit>().loadSampleQueue();
  }
}

Future<bool> _editValue(
  BuildContext context,
  String label,
  String initial,
  Future<void> Function(String) save,
) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) =>
            _ValueDialog(label: label, initial: initial, save: save),
      ) ??
      false;
}

class _ValueDialog extends StatefulWidget {
  final String label, initial;
  final Future<void> Function(String) save;
  const _ValueDialog({
    required this.label,
    required this.initial,
    required this.save,
  });
  @override
  State<_ValueDialog> createState() => _ValueDialogState();
}

class _ValueDialogState extends State<_ValueDialog> {
  late String value = widget.initial;
  bool saving = false, failed = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.label),
        content: TextFormField(
          autofocus: true,
          enabled: !saving,
          initialValue: widget.initial,
          onChanged: (v) => setState(() => value = v.trim()),
          decoration: InputDecoration(
            errorText: failed ? l.failureUnknown : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.pop(context),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            onPressed: saving || value.isEmpty || value == widget.initial
                ? null
                : () async {
                    setState(() => saving = true);
                    try {
                      await widget.save(value);
                      if (context.mounted) Navigator.pop(context, true);
                    } catch (_) {
                      if (mounted) {
                        setState(() {
                          saving = false;
                          failed = true;
                        });
                      }
                    }
                  },
            child: Text(l.commonSave),
          ),
        ],
      ),
    );
  }
}

Future<void> _reviewSample(
  BuildContext context,
  ProductionLabSample sample,
) async {
  final l = AppLocalizations.of(context)!;
  final actions = ProductionSampleActions(sl());
  final cubit = context.read<ProductionQualityCubit>();
  var request = actions.results(sample.id);
  final pending = sample.status == 'pending';
  final add = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PernitSheetHeader(title: l.prodQualitySampleLabel(sample.id)),
              FutureBuilder<List<ProductionLabResult>>(
                future: request,
                builder: (ctx, snapshot) {
                  if (snapshot.hasError) {
                    return TextButton(
                      onPressed: () =>
                          update(() => request = actions.results(sample.id)),
                      child: Text(l.failureRetry),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return Column(
                    children: [
                      for (final r in snapshot.data!)
                        ListTile(
                          title: Text(
                            '${r.parameterName ?? "#${r.parameterId}"} • ${r.value}',
                          ),
                          subtitle: Text(
                            [
                              r.measuredByName,
                              r.measuredAt
                                  ?.toLocal()
                                  .toString()
                                  .split('.')
                                  .first,
                            ].whereType<String>().join(' • '),
                          ),
                          trailing:
                              pending &&
                                  _hasPermission(
                                    r.isPhysical
                                        ? Permissions
                                              .changePhysicalLabResultProduct
                                        : Permissions.changeLabResultProduct,
                                  )
                              ? IconButton(
                                  tooltip: l.sampleEdit,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () async {
                                    if (await _editValue(
                                      ctx,
                                      l.sampleEdit,
                                      r.value,
                                      (v) => actions.edit(r, v),
                                    )) {
                                      if (ctx.mounted) {
                                        update(
                                          () => request = actions.results(
                                            sample.id,
                                          ),
                                        );
                                      }
                                      if (!cubit.isClosed) {
                                        await cubit.loadAll();
                                      }
                                    }
                                  },
                                )
                              : null,
                        ),
                    ],
                  );
                },
              ),
              if (pending && _canMeasure())
                PernitButton(
                  label: l.prodQualityCreateResult,
                  onPressed: () => Navigator.pop(ctx, true),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  if (add == true && context.mounted) {
    _showProductionResultSheet(context, initialSample: sample);
  }
}
