import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../domain/entities/production_silo.dart';
import '../../silo_mass_formatter.dart';
import 'silo_visual.dart';

class SiloStockLayersWidget extends StatelessWidget {
  final List<SiloStockLayer> layers;
  final bool hasMore;
  final bool loading;
  final VoidCallback? onLoadMore;

  const SiloStockLayersWidget({
    super.key,
    required this.layers,
    this.hasMore = false,
    this.loading = false,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (layers.isEmpty && !loading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32.r),
          child: Text(l10n.productionNoStockLayers),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 8.r),
      itemCount: layers.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= layers.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Center(
              child: loading
                  ? const CircularProgressIndicator()
                  : TextButton(
                      onPressed: onLoadMore,
                      child: Text(l10n.commonLoadMore),
                    ),
            ),
          );
        }
        final layer = layers[index];
        final ratio = layer.receivedQuantityKg > 0
            ? layer.availableQuantityKg / layer.receivedQuantityKg
            : 0.0;
        return Card(
          margin: EdgeInsets.only(bottom: 8.h),
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _sourceBadge(context, layer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        layer.recordReference,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: 0.0,
                    end: ratio.clamp(0.0, 1.0).toDouble(),
                  ),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 450),
                  builder: (_, value, _) => LinearProgressIndicator(
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    value: value,
                    backgroundColor: PernitColors.borderMuted,
                    color: siloLayerColor(
                      Theme.of(context).colorScheme,
                      layer.id,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${formatSiloTons(layer.availableQuantityKg)} / ${formatSiloTons(layer.receivedQuantityKg)} ${l10n.ton}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sourceBadge(BuildContext context, SiloStockLayer layer) {
    final l10n = AppLocalizations.of(context)!;
    final label = switch (layer.sourceType) {
      'received_raw_material' ||
      'raw_material_receipt' => l10n.siloReceiptLayer,
      'rework_lot' => l10n.siloReworkLayer,
      _ => layer.sourceType,
    };
    final color = siloLayerColor(Theme.of(context).colorScheme, layer.id);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.sp,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
