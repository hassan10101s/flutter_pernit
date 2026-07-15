import 'package:flutter/material.dart';

import '../../design_system/tokens/pernit_colors.dart';
import '../localization/generated/app_localizations.dart';

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: PernitColors.background,
      appBar: AppBar(
        backgroundColor: PernitColors.background,
        leading: Navigator.of(context).canPop() ? const BackButton() : null,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 56),
              const SizedBox(height: 16),
              Text(
                l10n.failureForbidden,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
