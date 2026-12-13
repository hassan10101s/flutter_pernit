import '../../../core/errors/api_result.dart';

enum DashboardMetric {
  receivingToday('receiving', 'today_count'),
  receivingPending('receiving', 'pending_count'),
  productionActive('production', 'active_orders'),
  productionCompleted('production', 'completed_today'),
  labPending('lab', 'pending_samples'),
  labCompleted('lab', 'completed_today'),
  qualityToday('qc', 'today_decisions'),
  qualityQuarantine('qc', 'quarantine_count'),
  salesToday('sales', 'today_orders'),
  salesBulk('sales', 'bulk_sales_today'),
  salesLoading('sales', 'loading_now'),
  salesCompleted('sales', 'completed_loadings_today'),
  salesDiscrepancies('sales', 'open_discrepancies'),
  inventoryCritical('inventory', 'critical_raw_count'),
  inventoryMovements('inventory', 'raw_movements_today'),
  purchasesToday('purchases', 'today_orders'),
  purchasesPending('purchases', 'pending_orders'),
  invoiceSalesDraft('invoices', 'sales_draft'),
  invoiceSalesOutstanding('invoices', 'sales_outstanding'),
  invoicePurchaseDraft('invoices', 'purchase_draft'),
  invoicePurchaseOutstanding('invoices', 'purchase_outstanding');

  final String section;
  final String key;
  const DashboardMetric(this.section, this.key);
}

class DashboardActivity {
  final String title;
  final String detail;
  final DateTime? timestamp;

  const DashboardActivity(this.title, this.detail, this.timestamp);
}

class DashboardChartPoint {
  final String label;
  final num value;
  final num? comparison;

  const DashboardChartPoint(this.label, this.value, [this.comparison]);
}

class DashboardSnapshot {
  final Map<DashboardMetric, int> counts;
  final DateTime timestamp;
  final int? healthScore;
  final List<DashboardActivity> activity;
  final List<DashboardChartPoint> production;
  final List<DashboardChartPoint> supplierRisks;

  const DashboardSnapshot({
    required this.counts,
    required this.timestamp,
    required this.healthScore,
    required this.activity,
    required this.production,
    required this.supplierRisks,
  });
  DashboardSnapshot merge(
    DashboardSnapshot update,
    Set<DashboardSection> sections,
  ) {
    final keys = sections.map((section) => section.key).toSet();
    return DashboardSnapshot(
      counts: Map.unmodifiable({
        for (final entry in counts.entries)
          if (!keys.contains(entry.key.section)) entry.key: entry.value,
        ...update.counts,
      }),
      timestamp: update.timestamp,
      healthScore: sections.contains(DashboardSection.health)
          ? update.healthScore
          : healthScore,
      activity: sections.contains(DashboardSection.activity)
          ? update.activity
          : activity,
      production: sections.contains(DashboardSection.charts)
          ? update.production
          : production,
      supplierRisks: sections.contains(DashboardSection.charts)
          ? update.supplierRisks
          : supplierRisks,
    );
  }
}

enum DashboardSection {
  health('health'),
  receiving('receiving'),
  lab('lab'),
  quality('qc'),
  production('production'),
  sales('sales'),
  invoices('invoices'),
  inventory('inventory'),
  purchases('purchases'),
  activity('activity_feed'),
  charts('charts');

  final String key;
  const DashboardSection(this.key);

  static DashboardSection? fromKey(Object? key) =>
      values.where((section) => section.key == key).firstOrNull;
}

typedef DashboardSignal = ({bool ready, DashboardSection? section});

abstract interface class DashboardRepository {
  Future<ApiResult<DashboardSnapshot>> load({Set<DashboardSection>? sections});
  Stream<DashboardSignal> watch();
}

class DashboardUseCase {
  final DashboardRepository _repository;

  const DashboardUseCase(this._repository);

  Future<ApiResult<DashboardSnapshot>> load({
    Set<DashboardSection>? sections,
  }) => _repository.load(sections: sections);
  Stream<DashboardSignal> watch() => _repository.watch();
}
