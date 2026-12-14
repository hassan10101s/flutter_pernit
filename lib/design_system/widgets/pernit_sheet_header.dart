import 'package:flutter/material.dart';

import '../tokens/pernit_colors.dart';
import 'pernit_action_icon_button.dart';

class PernitSheetHeader extends StatelessWidget {
  final String title;
  final Widget? subtitle;
  final bool canClose;

  const PernitSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.canClose = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: subtitle == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: PernitColors.primaryDark,
                ),
              ),
              ?subtitle,
            ],
          ),
        ),
        PernitActionIconButton(
          icon: Icons.close_rounded,
          variant: PernitIconButtonVariant.filledTonal,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          onPressed: canClose ? () => Navigator.of(context).pop() : null,
        ),
      ],
    );
  }
}
