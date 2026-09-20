import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';

class PernitInlineEmpty extends StatelessWidget {
  final IconData icon;
  final String message;
  final EdgeInsetsGeometry? padding;

  const PernitInlineEmpty({
    super.key,
    required this.icon,
    required this.message,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 12.r, vertical: 14.h),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderMuted),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.r, color: PernitColors.textSubtle),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: PernitColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
