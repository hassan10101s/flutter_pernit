import 'package:flutter/material.dart';

import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';

class InventoryPdfFab extends StatelessWidget {
  final String tooltip;
  final String heroTag;
  final VoidCallback? onPressed;

  const InventoryPdfFab({
    super.key,
    required this.tooltip,
    required this.heroTag,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PernitFloatingActionButton(
      heroTag: heroTag,
      tooltip: tooltip,
      icon: Icons.picture_as_pdf_outlined,
      size: 48,
      iconSize: 23,
      backgroundColor: PernitColors.danger.withValues(alpha: 0.12),
      foregroundColor: PernitColors.danger,
      onPressed: onPressed,
    );
  }
}
