import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../domain/entities/production_silo.dart';

class SiloMovementsWidget extends StatelessWidget {
  final List<SiloMovement> movements;
  final bool hasMore;
  final bool loading;
  final VoidCallback? onLoadMore;

  const SiloMovementsWidget({
    super.key,
    required this.movements,
    this.hasMore = false,
    this.loading = false,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (movements.isEmpty && !loading) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32.r),
          child: Text(l10n.inventoryMovementEmpty),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 12.r, vertical: 8.r),
      itemCount: movements.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= movements.length) {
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
        return _MovementTile(movement: movements[index]);
      },
    );
  }
}

class _MovementTile extends StatelessWidget {
  final SiloMovement movement;
  const _MovementTile({required this.movement});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = DateTime.tryParse(movement.recordedAt ?? '')?.toLocal();
    final material = MaterialLocalizations.of(context);
    final (icon, color, label) = _movementInfo(movement.movementType, l10n);
    return Card(
      margin: EdgeInsets.only(bottom: 6.h),
      child: ListTile(
        leading: CircleAvatar(
          radius: 18.r,
          backgroundColor: color.withAlpha(30),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Text(label),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${movement.quantityKg.toStringAsFixed(3)} ${l10n.siloKg}',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.sp),
            ),
            if (movement.relatedSilo != null)
              Text(
                '${l10n.siloName} #${movement.relatedSilo}',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: PernitColors.textMuted,
                ),
              ),
            if (movement.productionOrder case final id?)
              Text('${l10n.productionOrdersTitle} #$id'),
            if (movement.recordedByName case final name?)
              if (name.isNotEmpty) Text(name),
            if (movement.reason != null && movement.reason!.isNotEmpty)
              Text(
                movement.reason!,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: PernitColors.textMuted,
                ),
              ),
            if (time != null)
              Text(
                '${material.formatShortDate(time)} · ${material.formatTimeOfDay(TimeOfDay.fromDateTime(time))}',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: PernitColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

(IconData, Color, String) _movementInfo(
  MovementType type,
  AppLocalizations l10n,
) {
  return switch (type) {
    MovementType.warehouseReceipt => (
      Icons.arrow_downward_rounded,
      PernitColors.primary,
      l10n.inventoryMovementIn,
    ),
    MovementType.consumption => (
      Icons.arrow_upward_rounded,
      PernitColors.warning,
      l10n.productionConsumptionAction,
    ),
    MovementType.consumptionReversal => (
      Icons.restore_rounded,
      PernitColors.success,
      l10n.productionReverseAction,
    ),
    MovementType.siloTransferOut => (
      Icons.swap_horiz_rounded,
      PernitColors.warning,
      l10n.productionTransferSilo,
    ),
    MovementType.siloTransferIn => (
      Icons.swap_horiz_rounded,
      PernitColors.success,
      l10n.productionTransferSilo,
    ),
    MovementType.warehouseReturn => (
      Icons.warehouse_rounded,
      PernitColors.primary,
      l10n.commonReturn,
    ),
    MovementType.stockAdjustment => (
      Icons.tune_rounded,
      PernitColors.primary,
      l10n.productionAdjustStock,
    ),
  };
}
