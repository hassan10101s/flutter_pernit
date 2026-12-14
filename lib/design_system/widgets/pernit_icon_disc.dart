import 'package:flutter/material.dart';

import '../tokens/pernit_colors.dart';

class PernitIconDisc extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const PernitIconDisc(
    this.icon, {
    super.key,
    this.color = PernitColors.primary,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: .09),
    ),
    child: Icon(icon, color: color, size: size * .54),
  );
}
