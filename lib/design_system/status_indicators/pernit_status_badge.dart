import 'package:flutter/material.dart';

import '../tokens/pernit_colors.dart';

enum PernitStatusBadgeTone { pending, success, danger, neutral }

class PernitStatusBadge extends StatelessWidget {
  final String label;
  final PernitStatusBadgeTone tone;
  final double height;
  final double minWidth;
  final bool showDot;
  final bool onDark;

  const PernitStatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.height = 26,
    this.minWidth = 0,
    this.onDark = false,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (tone) {
      PernitStatusBadgeTone.success => (
        PernitColors.successInk,
        Icons.check_circle_outline_rounded,
      ),
      PernitStatusBadgeTone.pending => (
        PernitColors.amberDark,
        Icons.schedule_rounded,
      ),
      PernitStatusBadgeTone.danger => (
        PernitColors.danger,
        Icons.error_outline_rounded,
      ),
      PernitStatusBadgeTone.neutral => (
        PernitColors.textMuted,
        Icons.info_outline_rounded,
      ),
    };
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: height),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showDot) ...[
            if (onDark)
              Icon(
                Icons.circle,
                size: 9,
                color: tone == PernitStatusBadgeTone.success
                    ? PernitColors.liveDot
                    : PernitColors.textSubtle,
              )
            else
              Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 13,
                color: onDark ? PernitColors.textInverse : color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
