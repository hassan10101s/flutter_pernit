import 'package:flutter/material.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../domain/entities/production_silo.dart';
import '../../silo_mass_formatter.dart';

Color siloLayerColor(ColorScheme scheme, int id) {
  final colors = [
    scheme.primary,
    scheme.tertiary,
    scheme.secondary,
    scheme.inversePrimary,
  ];
  return colors[id % colors.length];
}

class SiloVisual extends StatelessWidget {
  final ProductionSilo silo;

  const SiloVisual({super.key, required this.silo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quantity = silo.totalQuantityKg;
    final capacity = silo.maxCapacityKg;
    final knownCapacity = capacity != null && capacity > 0;
    final stockedKg =
        quantity ??
        (silo.totalQuantityTon == null ? null : silo.totalQuantityTon! * 1000);
    final quantityLabel = stockedKg == null
        ? '—'
        : '${formatSiloTons(stockedKg)} ${l10n.ton}';
    final capacityLabel = knownCapacity
        ? '${formatSiloTons(capacity)} ${l10n.ton}'
        : '—';
    final layers =
        silo.stockLayers
            .where((layer) => layer.availableQuantityKg > 0)
            .toList()
          ..sort((a, b) {
            final time = (a.receivedAt ?? '').compareTo(b.receivedAt ?? '');
            return time == 0 ? a.id.compareTo(b.id) : time;
          });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: PernitColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: PernitColors.borderSoft),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (silo.rawMaterialName case final name?)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(name, style: theme.textTheme.titleSmall),
                  ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 225),
                    child: AspectRatio(
                      aspectRatio: 1.25,
                      child: Semantics(
                        label: l10n.siloStockLayers,
                        child: CustomPaint(
                          painter: _SiloPainter(
                            scheme,
                            layers,
                            stockedKg ?? 0,
                            knownCapacity ? capacity : null,
                            l10n.ton,
                            Directionality.of(context),
                            theme.textTheme.bodySmall?.fontFamily,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: PernitColors.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 7,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SiloMetric(
                            label: l10n.siloVisualStock,
                            value: quantityLabel,
                            emphasized: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SiloMetric(
                            label: l10n.siloVisualCapacity,
                            value: capacityLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (layers.isNotEmpty) ...[
          const SizedBox(height: 10),
          Semantics(
            label: l10n.siloStockLayers,
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                primary: false,
                scrollDirection: Axis.horizontal,
                itemCount: layers.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final layer = layers[index];
                  return Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: PernitColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: PernitColors.borderSoft),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 4,
                              backgroundColor: siloLayerColor(scheme, layer.id),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              layer.recordReference,
                              style: theme.textTheme.bodySmall,
                              textDirection: TextDirection.ltr,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${formatSiloTons(layer.availableQuantityKg)} ${l10n.ton}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: PernitColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SiloMetric extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _SiloMetric({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label  ',
            style: const TextStyle(color: PernitColors.textMuted),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              color: emphasized
                  ? theme.colorScheme.primary
                  : PernitColors.textStrong,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      style: theme.textTheme.bodySmall,
    );
  }
}

class _SiloPainter extends CustomPainter {
  final ColorScheme scheme;
  final List<SiloStockLayer> layers;
  final double quantity;
  final double? capacity;

  final String unit;
  final TextDirection direction;
  final String? fontFamily;

  const _SiloPainter(
    this.scheme,
    this.layers,
    this.quantity,
    this.capacity,
    this.unit,
    this.direction,
    this.fontFamily,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final halfWidth = size.width * .36;
    final left = center - halfWidth;
    final right = center + halfWidth;
    const top = 7.0;
    final bottom = size.height * .93;
    final body = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, size.height * .73)
      ..lineTo(center + halfWidth * .19, bottom)
      ..lineTo(center - halfWidth * .19, bottom)
      ..lineTo(left, size.height * .73)
      ..lineTo(left, top)
      ..close();
    canvas.drawPath(body, Paint()..color = scheme.surfaceContainerHigh);
    canvas.save();
    canvas.clipPath(body);
    final scale = capacity ?? quantity;
    if (scale > 0) {
      var lower = bottom;
      for (final layer in layers) {
        final upper =
            (lower - (bottom - top) * layer.availableQuantityKg / scale).clamp(
              top,
              bottom,
            );
        if (upper >= lower) break;
        canvas.drawRect(
          Rect.fromLTRB(left, upper, right, lower),
          Paint()..color = siloLayerColor(scheme, layer.id),
        );
        if (lower < bottom) {
          canvas.drawLine(
            Offset(left, lower),
            Offset(right, lower),
            Paint()
              ..color = scheme.surface
              ..strokeWidth = 1,
          );
        }
        final height = lower - upper;
        if (height >= 14) {
          final twoLines = height >= 30;
          final fill = siloLayerColor(scheme, layer.id);
          final foreground = fill.computeLuminance() > .44
              ? Colors.black
              : Colors.white;
          final label = TextPainter(
            text: TextSpan(
              style: TextStyle(
                color: foreground,
                fontFamily: fontFamily,
                fontSize: twoLines ? 10 : 9,
                fontWeight: FontWeight.w600,
              ),
              text: twoLines
                  ? '${formatSiloTons(layer.availableQuantityKg)} $unit\n${layer.recordReference}'
                  : '${formatSiloTons(layer.availableQuantityKg)} $unit · #${layer.id}',
            ),
            textAlign: TextAlign.center,
            textDirection: direction,
            maxLines: twoLines ? 2 : 1,
            ellipsis: '…',
          )..layout(maxWidth: halfWidth * 1.22);
          label.paint(
            canvas,
            Offset(
              center - label.width / 2,
              (upper + lower - label.height) / 2,
            ),
          );
          label.dispose();
        }
        lower = upper;
      }
    }
    canvas.restore();
    canvas.drawPath(
      body,
      Paint()
        ..color = scheme.outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SiloPainter oldDelegate) =>
      oldDelegate.scheme != scheme ||
      oldDelegate.layers != layers ||
      oldDelegate.quantity != quantity ||
      oldDelegate.capacity != capacity ||
      oldDelegate.unit != unit ||
      oldDelegate.direction != direction ||
      oldDelegate.fontFamily != fontFamily;
}
