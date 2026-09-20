import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../domain/entities/production_silo.dart';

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
        final ratio = layer.availableQuantityKg / layer.receivedQuantityKg;
        return Card(
          margin: EdgeInsets.only(bottom: 8.h),
          child: Padding(
            padding: EdgeInsets.all(12.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _sourceBadge(layer.sourceType),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        layer.receiptBatchCode ?? layer.supplierLotNo ?? '-',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                LinearProgressIndicator(
                  value: ratio.clamp(0.0, 1.0),
                  backgroundColor: PernitColors.borderMuted,
                ),
                SizedBox(height: 4.h),
                Text(
                  '${layer.availableQuantityKg.toStringAsFixed(1)} / ${layer.receivedQuantityKg.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sourceBadge(String sourceType) {
    final (label, color) = switch (sourceType) {
      'raw_material_receipt' => ('Receipt', PernitColors.primary),
      'rework_lot' => ('Rework', PernitColors.warning),
      'silo_transfer' => ('Transfer', PernitColors.success),
      _ => (sourceType, PernitColors.textMuted),
    };
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.sp, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
