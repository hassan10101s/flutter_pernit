import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';

enum PernitIconButtonVariant { plain, filledTonal }

class PernitActionIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final PernitIconButtonVariant variant;
  final Color? foregroundColor;
  final double iconSize;
  final bool isLoading;

  const PernitActionIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = PernitIconButtonVariant.plain,
    this.foregroundColor,
    this.iconSize = 20,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final iconWidget = isLoading
        ? SizedBox.square(
            dimension: iconSize.r,
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon, size: iconSize.r);
    final color = foregroundColor ?? PernitColors.textMuted;

    return switch (variant) {
      PernitIconButtonVariant.plain => IconButton(
        tooltip: tooltip,
        color: color,
        onPressed: effectiveOnPressed,
        icon: iconWidget,
      ),
      PernitIconButtonVariant.filledTonal => IconButton.filledTonal(
        tooltip: tooltip,
        color: foregroundColor,
        onPressed: effectiveOnPressed,
        icon: iconWidget,
      ),
    };
  }
}
