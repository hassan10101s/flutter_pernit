import 'package:flutter/material.dart';

import '../tokens/pernit_colors.dart';
import '../widgets/pernit_icon_disc.dart';
import '../widgets/pernit_button.dart';

Future<bool> showPernitConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      icon: Center(
        child: PernitIconDisc(
          danger ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
          color: danger ? PernitColors.danger : PernitColors.primary,
          size: 52,
        ),
      ),
      title: Text(title, textAlign: TextAlign.center),
      contentTextStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: PernitColors.textMuted,
        height: 1.6,
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actionsOverflowButtonSpacing: 8,
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        PernitButton(
          label: cancelLabel,
          variant: PernitButtonVariant.text,
          fullWidth: false,
          height: 48,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        PernitButton(
          label: confirmLabel,
          fullWidth: false,
          height: 48,
          tone: danger ? PernitButtonTone.danger : PernitButtonTone.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  return result == true;
}
