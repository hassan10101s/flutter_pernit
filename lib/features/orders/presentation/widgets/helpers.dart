import 'package:flutter/material.dart';

import '../../../../core/helpers/json_helpers.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/forms/pernit_lookup_autocomplete_field.dart';
import '../../domain/entities/order_lookup.dart';

PernitLookupItem<int> lookupItem(OrderLookup item) {
  return PernitLookupItem<int>(
    value: item.id,
    label: item.label,
    subtitle: item.subtitle,
  );
}

String dateText(DateTime? date) => formatDate(date) ?? '';

String purchaseStatusLabel(AppLocalizations l10n, String status) {
  return switch (status) {
    'ordered' => l10n.purchaseOrderStatusOrdered,
    'received' => l10n.purchaseOrderStatusReceived,
    'cancelled' => l10n.purchaseOrderStatusCancelled,
    _ => l10n.purchaseOrderStatusDraft,
  };
}

Future<bool> confirm(BuildContext context, String message) async {
  final l10n = AppLocalizations.of(context)!;
  return showPernitConfirmationDialog(
    context: context,
    title: l10n.commonConfirm,
    message: message,
    cancelLabel: l10n.commonCancel,
    confirmLabel: l10n.commonConfirm,
    danger: true,
  );
}

Future<String?> promptPurchaseLifecycleReason(
  BuildContext context, {
  required bool closing,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final controller = TextEditingController();
  try {
    return await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          closing ? l10n.purchaseOrderClose : l10n.purchaseOrderReopen,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              closing
                  ? l10n.purchaseOrderCloseConfirm
                  : l10n.purchaseOrderReopenConfirm,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLength: 1000,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: closing
                    ? l10n.purchaseOrderCloseReason
                    : l10n.purchaseOrderReopenReason,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.commonConfirm),
          ),
        ],
      ),
    );
  } finally {
    controller.dispose();
  }
}
