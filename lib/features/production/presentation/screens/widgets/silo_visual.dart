import 'package:flutter/material.dart';

import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../design_system/tokens/pernit_colors.dart';
import '../../../domain/entities/production_silo.dart';
import '../../silo_mass_formatter.dart';

Color siloLayerColor(ColorScheme scheme, int id) {
  final colors = [
    scheme.primary,
    PernitColors.teal,
    PernitColors.violet,
    PernitColors.amberDark,
    PernitColors.successInk,
  ];
  return colors[id % colors.length];
}

class SiloVisual extends StatelessWidget {
  final ProductionSilo? silo;
  final String? material;
  final double? stockKg;
  final double? capacityKg;
  final List<SiloStockLayer>? layersData;

  const SiloVisual({super.key, required ProductionSilo this.silo})
    : material = null,
      stockKg = null,
      capacityKg = null,
      layersData = null;
  const SiloVisual.storage({
    super.key,
    required this.material,
    required this.stockKg,
    required this.capacityKg,
    required this.layersData,
  }) : silo = null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inKg = silo?.inputUnit == 'kg';
    final unitLabel = inKg ? l10n.bulkRawSaleKg : l10n.ton;
    String format(double kg) => formatSiloTons(inKg ? kg * 1000 : kg);
    final quantity = silo?.totalQuantityKg ?? stockKg;
    final capacity = silo?.maxCapacityKg ?? capacityKg;
    final knownCapacity = capacity != null && capacity > 0;
    final stockedKg =
        quantity ??
        (silo?.totalQuantityTon == null
            ? null
            : silo!.totalQuantityTon! * 1000);
    final quantityLabel = stockedKg == null
        ? '—'
        : '${format(stockedKg)} $unitLabel';
    final capacityLabel = knownCapacity
        ? '${format(capacity)} $unitLabel'
        : '—';
    final layers = (layersData ?? silo!.stockLayers)
        .where((layer) => layer.availableQuantityKg > 0)
        .toList();
    // Storage layers already follow the warehouse FIFO order from the API.
    if (layersData == null) {
      layers.sort((a, b) {
        final time = (a.receivedAt ?? '').compareTo(b.receivedAt ?? '');
        return time == 0 ? a.id.compareTo(b.id) : time;
      });
    }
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        material ?? silo?.rawMaterialName ?? silo!.code,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (knownCapacity && stockedKg != null)
                      Text(
                        '${(stockedKg * 100 / capacity).toStringAsFixed(1)}%',
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: stockedKg > capacity
                              ? PernitColors.danger
                              : PernitColors.primary,
                        ),
                      ),
                  ],
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 258),
                    child: AspectRatio(
                      aspectRatio: 1.07,
                      child: Semantics(
                        label: l10n.siloStockLayers,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 950),
                          builder: (_, shine, _) => CustomPaint(
                            painter: _SiloPainter(
                              shine,
                              scheme,
                              layers,
                              stockedKg ?? 0,
                              knownCapacity ? capacity : null,
                              unitLabel,
                              inKg,
                              Directionality.of(context),
                              theme.textTheme.bodySmall?.fontFamily,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: PernitColors.surface,
                    borderRadius: BorderRadius.circular(16),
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
        if (layers.any((layer) => layer.isExpired))
          Text(l10n.productionExpired, style: const TextStyle(color: PernitColors.danger)),
        if (silo?.consumableQuantityKg != null &&
            silo!.consumableQuantityKg != stockedKg)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${l10n.productionConsumptionAction} • ${l10n.prodAvailable} ${format(silo!.availableForProductionKg)} $unitLabel',
              style: TextStyle(color: PernitColors.danger),
            ),
          ),
        if (layersData == null && layers.isNotEmpty) ...[
          const SizedBox(height: 10),
          Semantics(
            label: l10n.siloStockLayers,
            child: Column(
              children: [
                for (final layer in layers)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 9,
                          color: layer.isExpired ? PernitColors.danger : siloLayerColor(scheme, layer.id),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            layer.isExpired
                                ? '${l10n.productionExpired} • ${layer.recordReference}'
                                : layer.recordReference,
                            textDirection: TextDirection.ltr,
                            textAlign:
                                Directionality.of(context) == TextDirection.rtl
                                ? TextAlign.end
                                : TextAlign.start,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        Text(
                          '${format(layer.availableQuantityKg)} $unitLabel',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
              ],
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
  final bool inKg;
  final TextDirection direction;
  final String? fontFamily;

  final double shine;

  const _SiloPainter(
    this.shine,
    this.scheme,
    this.layers,
    this.quantity,
    this.capacity,
    this.unit,
    this.inKg,
    this.direction,
    this.fontFamily,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final halfWidth = size.width * .36;
    final left = center - halfWidth;
    final right = center + halfWidth;
    final top = size.height * .055;
    final bottom = size.height * .81;
    final frame = Rect.fromLTRB(left, top, right, bottom);
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(frame, const Radius.circular(5)));
    final steel = Paint()
      ..shader = LinearGradient(
        colors: [
          scheme.outline,
          scheme.surfaceContainerHighest,
          scheme.surface,
          scheme.outlineVariant,
          scheme.outline,
        ],
        stops: const [0, .18, .33, .72, 1],
      ).createShader(frame);
    final rail = Paint()
      ..color = scheme.outline
      ..strokeWidth = 1.3;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center, size.height * .963),
        width: halfWidth * 2.1,
        height: 9,
      ),
      Paint()..color = PernitColors.shadowSoft,
    );
    for (final x in [left + 9, right - 9]) {
      canvas.drawRect(
        Rect.fromLTRB(x - 3, bottom - 3, x + 3, size.height * .96),
        rail,
      );
      canvas.drawRect(
        Rect.fromLTRB(x - 7, size.height * .95, x + 7, size.height * .967),
        rail,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(left - 3, top - 5, right + 3, top + 2),
        const Radius.circular(2),
      ),
      steel,
    );
    canvas.drawLine(
      Offset(left - 2, top - 5),
      Offset(right + 2, top - 5),
      rail,
    );
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - 2)
        ..lineTo(center - 13, size.height * .925)
        ..lineTo(center + 13, size.height * .925)
        ..lineTo(right, bottom - 2)
        ..close(),
      steel,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center, size.height * .93),
        width: 29,
        height: 6,
      ),
      rail,
    );
    for (var i = 0; i <= 20; i++) {
      final y = top + frame.height * i / 20;
      canvas.drawLine(
        Offset(right + 6, y),
        Offset(right + (i % 5 == 0 ? 16 : 10), y),
        rail,
      );
    }
    canvas.drawPath(body, Paint()..color = scheme.surfaceContainerLow);
    canvas.save();
    canvas.clipPath(body);
    final scale = capacity ?? quantity;
    if (scale > 0 && layers.isEmpty && quantity > 0 && capacity != null) {
      canvas.drawRect(
        Rect.fromLTRB(
          left,
          bottom - frame.height * (quantity / scale).clamp(0, 1),
          right,
          bottom,
        ),
        Paint()..color = scheme.primary,
      );
    }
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
          final twoLines = height >= 40;
          final fill = siloLayerColor(scheme, layer.id);
          final foreground = fill.computeLuminance() > .44
              ? Colors.black
              : Colors.white;
          final label = TextPainter(
            text: TextSpan(
              style: TextStyle(
                color: foreground,
                fontFamily: fontFamily,
                fontSize: twoLines ? 11 : 10,
                height: 1.25,
                fontWeight: FontWeight.w600,
              ),
              text: twoLines
                  ? '${formatSiloTons(inKg ? layer.availableQuantityKg * 1000 : layer.availableQuantityKg)} $unit\n${layer.recordReference}'
                  : '${formatSiloTons(inKg ? layer.availableQuantityKg * 1000 : layer.availableQuantityKg)} $unit · #${layer.id}',
            ),
            textAlign: TextAlign.center,
            textDirection: direction,
            maxLines: twoLines ? 2 : 1,
            ellipsis: '…',
          )..layout(maxWidth: halfWidth * 1.78);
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
    canvas.drawRect(
      frame,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x44000000),
            Color(0x12FFFFFF),
            Color(0x00FFFFFF),
            Color(0x00000000),
            Color(0x49000000),
          ],
          stops: [0, .15, .32, .7, 1],
        ).createShader(frame),
    );
    if (shine < 1) {
      final x = left - 55 + shine * (frame.width + 110);
      final glint = Rect.fromLTRB(x - 26, top, x + 26, bottom);
      canvas.drawRect(
        glint,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x44FFFFFF), Color(0x00FFFFFF)],
          ).createShader(glint),
      );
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
      oldDelegate.shine != shine ||
      oldDelegate.scheme != scheme ||
      oldDelegate.layers != layers ||
      oldDelegate.quantity != quantity ||
      oldDelegate.capacity != capacity ||
      oldDelegate.unit != unit ||
      oldDelegate.inKg != inKg ||
      oldDelegate.direction != direction ||
      oldDelegate.fontFamily != fontFamily;
}
