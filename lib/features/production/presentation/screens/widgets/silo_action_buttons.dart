import 'package:flutter/material.dart';

import '../../../../../core/constants/permissions.dart';
import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/localization/generated/app_localizations.dart';
import '../../../../../core/routing/routes.dart';
import '../../../../../design_system/widgets/pernit_button.dart';
import '../../../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../../../auth/presentation/bloc/auth_session_state.dart';
import '../../../domain/entities/production_silo.dart';
import '../../production_workflow_presentation.dart';

bool hasSiloPermission(String permission) {
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

Future<void> openSiloOrderPicker(
  BuildContext context,
  ProductionSilo silo,
  SiloOrderAction action,
) => Navigator.pushNamed<void>(
  context,
  Routes.productionOrders,
  arguments: (
    siloId: silo.id,
    productionLine: silo.isShared ? null : silo.productionLine,
    action: action,
  ),
);

class SiloActionButtons extends StatelessWidget {
  final VoidCallback? onFill;
  final VoidCallback? onWithdraw;
  final VoidCallback onHistory;

  const SiloActionButtons({
    super.key,
    this.onFill,
    this.onWithdraw,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        PernitButton(
          variant: PernitButtonVariant.outlined,
          fullWidth: false,
          height: 44,
          onPressed: onWithdraw,
          icon: Icons.arrow_upward_rounded,
          label: l10n.siloWithdraw,
        ),
        PernitButton(
          fullWidth: false,
          height: 44,
          onPressed: onFill,
          icon: Icons.arrow_downward_rounded,
          label: l10n.siloFill,
        ),
        PernitButton(
          variant: PernitButtonVariant.text,
          fullWidth: false,
          height: 44,
          onPressed: hasSiloPermission(Permissions.viewSiloMovement)
              ? onHistory
              : null,
          icon: Icons.history_rounded,
          label: l10n.siloHistory,
        ),
      ],
    );
  }
}
