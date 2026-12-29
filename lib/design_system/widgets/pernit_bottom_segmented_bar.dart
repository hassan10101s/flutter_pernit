import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';

class PernitBottomSegmentedBarItem {
  final IconData icon;
  final String label;
  final bool enabled;
  final int badgeCount;

  const PernitBottomSegmentedBarItem({
    required this.icon,
    required this.label,
    this.enabled = true,
    this.badgeCount = 0,
  });
}

class PernitBottomSegmentedBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<PernitBottomSegmentedBarItem> items;

  const PernitBottomSegmentedBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: PernitColors.surface,
          border: Border(top: BorderSide(color: PernitColors.border)),
        ),
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              Expanded(
                child: _BarItem(
                  item: items[index],
                  isSelected: selectedIndex == index,
                  onTap: items[index].enabled ? () => onSelected(index) : null,
                ),
              ),
              if (index < items.length - 1) SizedBox(width: 8.w),
            ],
          ],
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  final PernitBottomSegmentedBarItem item;
  final bool isSelected;
  final VoidCallback? onTap;

  const _BarItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = isSelected && item.enabled;
    return Semantics(
      button: true,
      enabled: item.enabled,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
          decoration: BoxDecoration(
            color: isActive ? PernitColors.primary : PernitColors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge.count(
                count: item.badgeCount,
                isLabelVisible: item.badgeCount > 0,
                backgroundColor: PernitColors.danger,
                textColor: PernitColors.textInverse,
                alignment: AlignmentDirectional.topEnd,
                offset: Offset(10.w, -8.h),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: !item.enabled
                      ? PernitColors.textSubtle
                      : isActive
                      ? PernitColors.textInverse
                      : PernitColors.textMuted,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                item.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: !item.enabled
                      ? PernitColors.textSubtle
                      : isActive
                      ? PernitColors.textInverse
                      : PernitColors.textStrong,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
