import 'package:flutter/material.dart';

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
      title: Text(title),
      content: Text(message),
      actions: [
        PernitButton(
          label: cancelLabel,
          variant: PernitButtonVariant.text,
          fullWidth: false,
          height: 40,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        PernitButton(
          label: confirmLabel,
          fullWidth: false,
          height: 40,
          tone: danger ? PernitButtonTone.danger : PernitButtonTone.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );
  return result == true;
}
