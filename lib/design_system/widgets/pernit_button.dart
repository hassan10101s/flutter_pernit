import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';

enum PernitButtonVariant { filled, outlined, text }

enum PernitButtonTone { primary, danger }

class PernitButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final PernitButtonVariant variant;
  final bool fullWidth;
  final double height;
  final double borderRadius;
  final PernitButtonTone tone;

  const PernitButton({
    super.key,
    required this.label,
    this.icon,
    this.isLoading = false,
    required this.onPressed,
    this.variant = PernitButtonVariant.filled,
    this.fullWidth = true,
    this.height = 52,
    this.borderRadius = 12,
    this.tone = PernitButtonTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      PernitButtonVariant.filled => FilledButton.styleFrom(
        backgroundColor: _filledBackground,
        foregroundColor: _filledForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
        ),
      ),
      PernitButtonVariant.outlined => OutlinedButton.styleFrom(
        foregroundColor: _outlinedForeground,
        side: _outlinedSide,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
        ),
      ),
      PernitButtonVariant.text => TextButton.styleFrom(
        foregroundColor: _outlinedForeground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius.r),
        ),
      ),
    };
    final effectiveOnPressed = isLoading ? null : onPressed;
    final iconWidget = _iconWidget;
    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final button = _buildButton(
      effectiveOnPressed: effectiveOnPressed,
      iconWidget: iconWidget,
      labelWidget: labelWidget,
      style: style,
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: height.h.clamp(height * 0.93, height * 1.15).toDouble(),
      child: button,
    );
  }

  Widget? get _iconWidget {
    if (isLoading) {
      return SizedBox.square(
        dimension: 18.r,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }
    final iconData = icon;
    return iconData == null ? null : Icon(iconData);
  }

  Widget _buildButton({
    required VoidCallback? effectiveOnPressed,
    required Widget? iconWidget,
    required Widget labelWidget,
    required ButtonStyle style,
  }) {
    final hasIcon = iconWidget != null;
    return switch (variant) {
      PernitButtonVariant.filled =>
        hasIcon
            ? FilledButton.icon(
                onPressed: effectiveOnPressed,
                icon: iconWidget,
                label: labelWidget,
                style: style,
              )
            : FilledButton(
                onPressed: effectiveOnPressed,
                style: style,
                child: labelWidget,
              ),
      PernitButtonVariant.outlined =>
        hasIcon
            ? OutlinedButton.icon(
                onPressed: effectiveOnPressed,
                icon: iconWidget,
                label: labelWidget,
                style: style,
              )
            : OutlinedButton(
                onPressed: effectiveOnPressed,
                style: style,
                child: labelWidget,
              ),
      PernitButtonVariant.text =>
        hasIcon
            ? TextButton.icon(
                onPressed: effectiveOnPressed,
                icon: iconWidget,
                label: labelWidget,
                style: style,
              )
            : TextButton(
                onPressed: effectiveOnPressed,
                style: style,
                child: labelWidget,
              ),
    };
  }

  Color? get _filledBackground {
    return tone == PernitButtonTone.danger ? PernitColors.danger : null;
  }

  Color? get _filledForeground {
    return tone == PernitButtonTone.danger ? PernitColors.textInverse : null;
  }

  Color? get _outlinedForeground {
    return tone == PernitButtonTone.danger ? PernitColors.danger : null;
  }

  BorderSide? get _outlinedSide {
    return tone == PernitButtonTone.danger
        ? const BorderSide(color: PernitColors.danger)
        : null;
  }
}
