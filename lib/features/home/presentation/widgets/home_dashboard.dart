import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/status_indicators/pernit_status_badge.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_action_icon_button.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../domain/dashboard.dart';
import '../../domain/entities/home_menu_section.dart';
import '../bloc/dashboard_cubit.dart';
import 'home_menu_section_presentation.dart';

class HomeDashboard extends StatelessWidget {
  final List<HomeMenuSection> sections;
  final ValueChanged<HomeMenuSection> onOpenSection;

  const HomeDashboard({
    super.key,
    required this.sections,
    required this.onOpenSection,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<DashboardCubit>()..refresh(),
    child: BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        final refresh = context.read<DashboardCubit>().refresh;
        if (state.denied) {
          final shortcuts = sections.where(
            (section) => section != HomeMenuSection.overview,
          );
          if (shortcuts.isEmpty) {
            return Center(child: Text(l10n.dashboardNoShortcuts));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final section in shortcuts)
                Card(
                  child: ListTile(
                    leading: Icon(homeMenuIconForSection(section)),
                    title: Text(homeMenuLabelForSection(l10n, section)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onOpenSection(section),
                  ),
                ),
            ],
          );
        }
        final snapshot = state.snapshot;
        if (snapshot == null) {
          if (state.checking) {
            return const Center(child: CircularProgressIndicator());
          }
          return PernitErrorView(
            message: FailureMessageLocalizer.messageForFailure(
              l10n,
              state.failure!,
            ),
            actionLabel: l10n.commonRetry,
            onRetry: refresh,
          );
        }
        return _DashboardContent(
          snapshot: snapshot,
          live: state.connected && state.failure == null,
          refresh: refresh,
          onOpen: (section) =>
              sections.contains(section) ? () => onOpenSection(section) : null,
        );
      },
    ),
  );
}

class _DashboardContent extends StatelessWidget {
  final DashboardSnapshot snapshot;
  final bool live;
  final Future<void> Function() refresh;
  final VoidCallback? Function(HomeMenuSection) onOpen;

  const _DashboardContent({
    required this.snapshot,
    required this.live,
    required this.refresh,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final material = MaterialLocalizations.of(context);
    String time(DateTime timestamp) =>
        material.formatTimeOfDay(TimeOfDay.fromDateTime(timestamp.toLocal()));
    String count(DashboardMetric metric) {
      final value = snapshot.counts[metric];
      return value == null ? '—' : material.formatDecimal(value);
    }

    final headline = [
      (
        l10n.dashboardReceivingToday,
        DashboardMetric.receivingToday,
        Icons.local_shipping_outlined,
        PernitColors.primary,
        HomeMenuSection.rawMaterialEntry,
      ),
      (
        l10n.dashboardProductionActive,
        DashboardMetric.productionActive,
        Icons.factory_outlined,
        PernitColors.teal,
        HomeMenuSection.production,
      ),
      (
        l10n.dashboardLabPending,
        DashboardMetric.labPending,
        Icons.science_outlined,
        PernitColors.violet,
        HomeMenuSection.rawQuality,
      ),
      (
        l10n.dashboardSalesLoading,
        DashboardMetric.salesLoading,
        Icons.inventory_2_outlined,
        PernitColors.amberDark,
        HomeMenuSection.salesOrders,
      ),
    ];
    final panels = [
      (
        l10n.salesOrdersTitle,
        HomeMenuSection.salesOrders,
        [
          (l10n.dashboardSalesToday, DashboardMetric.salesToday),
          (l10n.dashboardSalesBulk, DashboardMetric.salesBulk),
          (l10n.dashboardSalesCompleted, DashboardMetric.salesCompleted),
        ],
      ),
      (
        l10n.salesInvoicesTitle,
        HomeMenuSection.salesInvoices,
        [
          (l10n.dashboardInvoiceDraft, DashboardMetric.invoiceSalesDraft),
          (
            l10n.dashboardInvoiceCollection,
            DashboardMetric.invoiceSalesOutstanding,
          ),
        ],
      ),
      (
        l10n.purchaseInvoicesTitle,
        HomeMenuSection.purchaseInvoices,
        [
          (l10n.dashboardInvoiceDraft, DashboardMetric.invoicePurchaseDraft),
          (
            l10n.dashboardInvoicePayment,
            DashboardMetric.invoicePurchaseOutstanding,
          ),
        ],
      ),
      (
        l10n.dashboardFollowUp,
        HomeMenuSection.rawInventory,
        [
          (l10n.dashboardCriticalStock, DashboardMetric.inventoryCritical),
          (
            l10n.dashboardLoadingDiscrepancies,
            DashboardMetric.salesDiscrepancies,
          ),
          (l10n.dashboardQuarantine, DashboardMetric.qualityQuarantine),
        ],
      ),
      (
        l10n.dashboardOperations,
        HomeMenuSection.production,
        [
          (l10n.dashboardReceivingPending, DashboardMetric.receivingPending),
          (
            l10n.dashboardProductionCompleted,
            DashboardMetric.productionCompleted,
          ),
          (l10n.dashboardLabCompleted, DashboardMetric.labCompleted),
          (l10n.dashboardQualityDecisions, DashboardMetric.qualityToday),
          (
            l10n.dashboardInventoryMovements,
            DashboardMetric.inventoryMovements,
          ),
        ],
      ),
      (
        l10n.purchaseOrdersTitle,
        HomeMenuSection.purchaseOrders,
        [
          (l10n.dashboardPurchasesToday, DashboardMetric.purchasesToday),
          (l10n.dashboardPurchasesPending, DashboardMetric.purchasesPending),
        ],
      ),
    ];

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 22),
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [PernitColors.primaryDark, PernitColors.primary],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    PernitStatusBadge(
                      label: live
                          ? l10n.dashboardLive
                          : l10n.dashboardLastSnapshot,
                      tone: live
                          ? PernitStatusBadgeTone.success
                          : PernitStatusBadgeTone.neutral,
                      onDark: true,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.dashboardUpdated(time(snapshot.timestamp)),
                        style: text.bodySmall?.copyWith(
                          color: PernitColors.textInverse,
                        ),
                      ),
                    ),
                    PernitActionIconButton(
                      icon: Icons.refresh_rounded,
                      foregroundColor: PernitColors.textInverse,
                      tooltip: l10n.commonRetry,
                      onPressed: refresh,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 680
                        ? 4
                        : constraints.maxWidth < 248
                        ? 1
                        : 2;
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      mainAxisExtent: 104,
                      children: [
                        for (final (label, metric, icon, accent, section)
                            in headline)
                          _MetricCard(
                            label: label,
                            value: count(metric),
                            icon: icon,
                            accent: accent,
                            onTap: onOpen(section),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          for (final (title, section, rows) in panels) ...[
            const SizedBox(height: 12),
            _DashboardCard(
              child: Column(
                children: [
                  _PanelHeader(
                    icon: homeMenuIconForSection(section),
                    label: title,
                    onTap: onOpen(section),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  for (final (label, metric) in rows)
                    _Reading(label: label, value: count(metric)),
                ],
              ),
            ),
            if (section == HomeMenuSection.purchaseInvoices &&
                snapshot.production.isNotEmpty) ...[
              const SizedBox(height: 12),
              _DashboardChart(
                title: l10n.dashboardProductionChart,
                points: snapshot.production,
                series: (l10n.dashboardActual, l10n.dashboardPlanned),
              ),
            ],
          ],
          if (snapshot.healthScore case final score?) ...[
            const SizedBox(height: 12),
            _DashboardCard(
              child: _Reading(
                label: l10n.dashboardHealth,
                value: '${material.formatDecimal(score)}%',
              ),
            ),
          ],
          const SizedBox(height: 12),
          _DashboardCard(
            child: ExpansionTile(
              leading: const Icon(
                Icons.history_rounded,
                color: PernitColors.primary,
              ),
              title: Text(l10n.dashboardActivity, style: text.titleSmall),
              initiallyExpanded: true,
              children: [
                if (snapshot.activity.isEmpty)
                  _Reading(label: l10n.commonNoResults, value: ''),
                for (final item in snapshot.activity.take(5))
                  ListTile(
                    dense: true,
                    title: Text(item.title),
                    subtitle: item.detail.isEmpty ? null : Text(item.detail),
                    trailing: item.timestamp == null
                        ? null
                        : Text(time(item.timestamp!)),
                  ),
              ],
            ),
          ),
          if (snapshot.supplierRisks.isNotEmpty) ...[
            const SizedBox(height: 12),
            _DashboardChart(
              title: l10n.dashboardSupplierChart,
              points: snapshot.supplierRisks,
              series: (l10n.dashboardRejected, null),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _DashboardCard(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        value,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: PernitColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: .1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: PernitColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final Widget child;
  const _DashboardCard({required this.child});

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: PernitColors.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: PernitColors.borderMuted),
    ),
    child: child,
  );
}

class _PanelHeader extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  const _PanelHeader({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    minLeadingWidth: 0,
    horizontalTitleGap: 10,
    leading: Icon(icon, color: PernitColors.primary, size: 22),
    title: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(color: PernitColors.primaryDark),
    ),
    trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );
}

class _Reading extends StatelessWidget {
  final String label;
  final String value;
  const _Reading({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: PernitColors.textMuted),
          ),
        ),
        const SizedBox(width: 10),
        if (value.isNotEmpty)
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: PernitColors.primaryDark,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    ),
  );
}

class _DashboardChart extends StatelessWidget {
  final String title;
  final List<DashboardChartPoint> points;
  final (String primary, String? comparison) series;
  const _DashboardChart({
    required this.title,
    required this.points,
    required this.series,
  });

  @override
  Widget build(BuildContext context) {
    final (primary, comparison) = series;
    final theme = Theme.of(context);
    final actualColor = theme.colorScheme.primary;
    const plannedColor = PernitColors.textSubtle;
    final maximum = points.fold<num>(
      1,
      (max, item) => [
        max,
        item.value,
        item.comparison ?? 0,
      ].reduce((a, b) => a > b ? a : b),
    );
    return _DashboardCard(
      child: ExpansionTile(
        leading: Icon(Icons.bar_chart_rounded, color: actualColor, size: 21),
        title: Text(title, style: theme.textTheme.titleSmall),
        initiallyExpanded: comparison != null,
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          if (comparison != null)
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _ChartLegend(label: primary, color: actualColor),
                _ChartLegend(label: comparison, color: plannedColor),
              ],
            ),
          for (final point in points)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      point.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Column(
                      children: [
                        _ChartBar(
                          label: primary,
                          value: point.value,
                          maximum: maximum,
                          color: actualColor,
                        ),
                        if ((comparison, point.comparison) case (
                          final label?,
                          final planned?,
                        )) ...[
                          const SizedBox(height: 4),
                          _ChartBar(
                            label: label,
                            value: planned,
                            maximum: maximum,
                            color: plannedColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final String label;
  final num value;
  final num maximum;
  final Color color;

  const _ChartBar({
    required this.label,
    required this.value,
    required this.maximum,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: '$label $value',
    child: Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: (value / maximum).clamp(0, 1).toDouble(),
            color: color,
            backgroundColor: PernitColors.borderSoft,
            borderRadius: BorderRadius.circular(4),
            minHeight: 7,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 52,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              '$value',
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ChartLegend extends StatelessWidget {
  final String label;
  final Color color;

  const _ChartLegend({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 8, color: color),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
