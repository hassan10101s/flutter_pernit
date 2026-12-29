part of '../production_workflow_presentation.dart';

class MaterialOriginScreen extends StatefulWidget {
  final bool returned;
  const MaterialOriginScreen({super.key, required this.returned});
  @override
  State<MaterialOriginScreen> createState() => _MaterialOriginScreenState();
}

class _MaterialOriginScreenState extends State<MaterialOriginScreen> {
  late Future<ApiResult<List<MaterialStockOrigin>>> _result;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _result = sl<LoadProductionWorkflowUseCase>().origins(
      returned: widget.returned,
    );
  }

  Future<void> _refresh() async {
    setState(
      () => _result = sl<LoadProductionWorkflowUseCase>().origins(
        returned: widget.returned,
      ),
    );
    await _result;
  }

  Future<void> _fill(MaterialStockOrigin item) async {
    if (_busy || item.materialId == null) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final repo = sl<ProductionSiloRepository>();
      final available = <ProductionSilo>[];
      var page = 1;
      while (true) {
        final result = await repo.fetchSilos(page: page++);
        if (!mounted) return;
        if (result case ApiFailure(:final failure)) {
          PernitFeedback.error(
            context,
            FailureMessageLocalizer.messageForFailure(l10n, failure),
          );
          return;
        }
        final data = (result as ApiSuccess).data;
        for (final ProductionSilo silo in data.items) {
          if (silo.currentRawMaterial != null &&
              silo.currentRawMaterial != item.materialId) {
            continue;
          }
          if (silo.stockLayers.any(
            (layer) => layer.availableQuantityKg > 0 && layer.reworkLot == null,
          )) {
            continue;
          }
          if (silo.maxCapacityKg != null &&
              (silo.totalQuantityKg ?? 0) >= silo.maxCapacityKg!) {
            continue;
          }
          available.add(silo);
        }
        if (!data.hasMore) break;
      }
      if (!mounted) return;
      if (available.isEmpty) {
        PernitFeedback.warning(context, l10n.productionNoSilos);
        return;
      }
      final silo = await _showProductionSheet<ProductionSilo>(
        context: context,
        title: l10n.productionSiloStandaloneLoad,
        builder: (sheet) => Column(
          children: [
            for (final silo in available)
              ListTile(
                title: Text(silo.name),
                subtitle: Text(silo.productionLineName ?? silo.code),
                onTap: () => Navigator.pop(sheet, silo),
              ),
          ],
        ),
      );
      if (silo == null || !mounted) return;
      final ok = await openStandaloneSiloLoad(
        context,
        silo,
        selectedMaterialId: item.materialId,
        selectedMaterialName: item.name,
        selectedReworkLot: item.id,
      );
      if (ok && mounted) await _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.returned ? l10n.prodReturnedStock : l10n.prodReworkStock,
        ),
      ),
      body: FutureBuilder<ApiResult<List<MaterialStockOrigin>>>(
        future: _result,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data case ApiFailure(:final failure)) {
            return Center(
              child: TextButton(
                onPressed: _refresh,
                child: Text(
                  FailureMessageLocalizer.messageForFailure(l10n, failure),
                ),
              ),
            );
          }
          final items =
              (snapshot.data as ApiSuccess<List<MaterialStockOrigin>>?)?.data ??
              [];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              itemCount: items.isEmpty ? 1 : items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                if (items.isEmpty) {
                  return PernitInlineEmpty(
                    icon: Icons.inventory_2_outlined,
                    message: l10n.commonNoResults,
                  );
                }
                final item = items[index];
                return Card(
                  color: PernitColors.surface,
                  child: ListTile(
                    leading: Icon(
                      widget.returned
                          ? Icons.assignment_return_outlined
                          : Icons.recycling,
                      color: PernitColors.primary,
                    ),
                    title: Text(item.name.isEmpty ? item.reference : item.name),
                    subtitle: Text(
                      [
                        item.reference,
                        item.warehouse,
                        _mass(item.quantityKg.toString(), l10n),
                        if (item.packages != null)
                          '${l10n.productionBagCount} ${item.packages}',
                        if (item.reason?.isNotEmpty == true) item.reason!,
                      ].join('\n'),
                    ),
                    trailing: widget.returned
                        ? null
                        : IconButton(
                            tooltip: l10n.siloFill,
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed:
                                _busy ||
                                    item.quantityKg <= 0 ||
                                    !hasSiloPermission(
                                      Permissions.fillProductionSilo,
                                    )
                                ? null
                                : () => _fill(item),
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
