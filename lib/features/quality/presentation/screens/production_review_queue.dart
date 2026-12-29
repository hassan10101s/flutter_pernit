part of 'production_quality_screen.dart';

class _ReviewQueue extends StatefulWidget {
  final bool differences;
  const _ReviewQueue({super.key, required this.differences});
  @override
  State<_ReviewQueue> createState() => _ReviewQueueState();
}

class _ReviewQueueState extends State<_ReviewQueue> {
  final api = ProductionSampleActions(sl());
  late String kind = widget.differences ? 'weight' : 'hold';
  final rows = <Map<String, dynamic>>[];
  int page = 0;
  bool busy = false, error = false, more = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool append = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = false;
      if (!append) {
        rows.clear();
        more = false;
        page = 0;
      }
    });
    try {
      final response = await api.queue(kind, page + 1);
      if (!mounted) return;
      setState(() {
        rows.addAll(response.items);
        more = response.more;
        page++;
      });
    } catch (_) {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: PernitSegmentedControl<String>(
            value: kind == 'count-history' ? 'count' : kind,
            onChanged: (v) {
              if (!busy) {
                kind = v;
                _load();
              }
            },
            items: widget.differences
                ? [
                    PernitSegmentedControlItem(
                      value: 'weight',
                      label: l.qScale,
                      icon: Icons.scale_outlined,
                    ),
                    PernitSegmentedControlItem(
                      value: 'count',
                      label: l.qCount,
                      icon: Icons.inventory_2_outlined,
                    ),
                  ]
                : [
                    PernitSegmentedControlItem(
                      value: 'hold',
                      label: l.qOnHold,
                      icon: Icons.pause_circle_outline,
                    ),
                    PernitSegmentedControlItem(
                      value: 'quarantine',
                      label: l.prodQualityStatusQuarantine,
                      icon: Icons.lock_outline,
                    ),
                  ],
          ),
        ),
        Row(
          children: [
            if (kind.startsWith('count'))
              TextButton.icon(
                icon: const Icon(Icons.history),
                onPressed: busy
                    ? null
                    : () {
                        kind = kind == 'count' ? 'count-history' : 'count';
                        _load();
                      },
                label: Text(kind == 'count' ? l.qualityRecords : l.qCount),
              ),
            const Spacer(),
            IconButton(
              onPressed: busy ? null : _load,
              tooltip: l.rawWorkflowRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (busy) const LinearProgressIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i < rows.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _row(rows[i], l),
                  );
                }
                if (error || more) {
                  return TextButton(
                    onPressed: busy ? null : () => _load(append: page > 0),
                    child: Text(error ? l.failureRetry : l.rawWorkflowLoadMore),
                  );
                }
                if (!busy && rows.isEmpty) {
                  return _EmptyState(message: l.qEmpty);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(Map<String, dynamic> row, AppLocalizations l) {
    final weight = kind == 'weight';
    final count = kind.startsWith('count');
    final can = _hasPermission(Permissions.decideProductQuality);
    final header = [
      row['product'],
      row['code'],
      row['vehicle'],
      row['number'],
    ].whereType<String>().join(' • ');
    String info(String label, Object? value) => '$label  ${value ?? "—"}';
    String audit(String prefix) {
      final at = DateTime.tryParse('${row['${prefix}at']}')?.toLocal();
      return [
        row['${prefix}by'],
        at?.toString().split('.').first,
      ].whereType<String>().join(' • ');
    }

    Widget action(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: PernitButton(
        label: label,
        onPressed: busy ? null : () => _act(row, label, value, header),
      ),
    );
    final note = row['note']?.toString() ?? '';
    return PernitWorkflowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(header, style: Theme.of(context).textTheme.titleMedium),
          if (weight) ...[
            Text(info(l.qExpected, row['expected'])),
            Text(info(l.qActual, row['actual'])),
            Text(
              info(
                l.qDifference,
                ((double.tryParse('${row['actual']}') ?? 0) -
                        (double.tryParse('${row['expected']}') ?? 0))
                    .toStringAsFixed(3),
              ),
            ),
          ] else ...[
            Text(info(l.qProduced, row['produced'])),
            if (count) ...[
              Text(info(l.qAccepted, row['accepted'])),
              Text(info(l.whReceived, row['received'])),
              Text(
                info(
                  l.qCountDiff,
                  (row['received'] as int) - (row['accepted'] as int),
                ),
              ),
              if (row['verified'] != null)
                Text(info(l.qRecount, row['verified'])),
            ] else
              Text(info(l.qHeld, row['bags'])),
          ],
          if (note.isNotEmpty) Text(note),
          for (final prefix in ['', 'stopped_', 'reviewed_'])
            if (audit(prefix).isNotEmpty)
              Text(audit(prefix), style: Theme.of(context).textTheme.bodySmall),
          if (kind == 'count' && can) action(l.qReviewCount, 'count'),
          if (weight && can) ...[
            if (row['packing_issue'] == true)
              Text(l.qPackingIssue)
            else ...[
              if (row['stopped'] != true)
                action(l.qStop, 'stop')
              else
                Text(l.qStopped),
              action(l.qWeighSample, 'sample'),
            ],
          ],
          if (kind == 'hold' && can) action(l.batchFollowUp, 'resolve'),
          if (kind == 'quarantine' &&
              _hasPermission('erpsystem.release_finishedgoodsbatch') &&
              row['reserved'] == 0 &&
              row['undecided'] == 0)
            action(l.qualityDispositionRelease, 'release'),
          if (!weight && !count)
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      await Navigator.pushNamed(
                        context,
                        Routes.productQualityWorkspace,
                        arguments: (row['order'] as int, row['batch'] as int),
                      );
                      if (mounted) await _load();
                    },
              child: Text(l.qualityOpenWorkspace),
            ),
        ],
      ),
    );
  }

  Future<void> _act(
    Map<String, dynamic> row,
    String label,
    String action,
    String header,
  ) async {
    final l = AppLocalizations.of(context)!;
    final form = GlobalKey<FormState>();
    final data = <String, dynamic>{};
    String? disposition;
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        Widget field(
          String name,
          String title, {
          bool decimal = false,
          bool text = false,
        }) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextFormField(
            decoration: InputDecoration(labelText: title),
            keyboardType: text
                ? TextInputType.text
                : TextInputType.numberWithOptions(decimal: decimal),
            maxLength: text ? 500 : null,
            validator: (input) {
              final v = input?.trim() ?? '';
              if (text) {
                if (v.isEmpty) return l.qRequired;
                data[name] = v;
                return null;
              }
              final number = v
                  .replaceAll('٫', '.')
                  .replaceAll(',', '.')
                  .replaceAllMapped(
                    RegExp('[٠-٩]'),
                    (m) => '${m[0]!.codeUnitAt(0) - 1632}',
                  );
              final n = decimal
                  ? double.tryParse(number)
                  : int.tryParse(number);
              if (n == null ||
                  !n.isFinite ||
                  n < 0 ||
                  n == 0 && name != 'verified_bags' ||
                  decimal && !RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(number)) {
                return l.qInvalid;
              }
              data[name] = decimal ? number : n;
              return null;
            },
          ),
        );
        return AlertDialog(
          scrollable: true,
          title: Text(label),
          content: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(header),
                if (action == 'count') ...[
                  Text(
                    '${l.qAccepted} ${row['accepted']} • ${l.whReceived} ${row["received"]}',
                  ),
                  field('verified_bags', l.qRecount),
                ],
                if (action == 'sample') ...[
                  Text(l.qSampleHint),
                  field('sample_bag_count', l.qSampleBags),
                  field(
                    'sample_total_weight_kg',
                    l.qSampleWeight,
                    decimal: true,
                  ),
                ],
                if (action == 'resolve')
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l.qualityDisposition,
                    ),
                    items: [
                      for (final e in {
                        'accepted': l.qualityDispositionRelease,
                        'rework': l.qualityDispositionRework,
                        'repack': l.qualityDispositionRepack,
                        'waste_sale': l.qualityDispositionWaste,
                      }.entries)
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                    ],
                    onChanged: (v) => disposition = v,
                    validator: (v) => v == null ? l.qRequired : null,
                  ),
                if (action == 'resolve' || action == 'release')
                  Text('${l.qHeld} ${row["bags"]}'),
                if (action == 'sample' || action == 'stop' || action == 'count')
                  field('note', l.qNote, text: true),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: Text(l.commonSave),
            ),
          ],
        );
      },
    );
    if (!mounted || submitted != true) return;
    setState(() => busy = true);
    try {
      final result = await api.review(
        row['id'] as int,
        action,
        data,
        disposition: disposition,
      );
      if (!mounted) return;
      PernitFeedback.success(context, switch (result['decision']) {
        'stopped' => l.qStopped,
        'packing_issue' => l.qPackingIssue,
        'scale_issue' => l.qScaleIssue,
        'acceptable_tolerance' => l.qTolerance,
        _ => l.qualityDecisionSaved,
      });
      setState(() => busy = false);
      await _load();
      if (mounted) await context.read<ProductionQualityCubit>().loadAll();
    } catch (_) {
      if (mounted) PernitFeedback.error(context, l.qReviewFailed);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
