import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';
import '../tokens/pernit_font_weights.dart';

class PernitSegmentedControlItem<T> {
  final T value;
  final IconData icon;
  final String label;
  final bool enabled;
  final int badgeCount;

  const PernitSegmentedControlItem({
    required this.value,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.badgeCount = 0,
  });
}

class PernitSegmentedControl<T> extends StatelessWidget {
  final T value;
  final List<PernitSegmentedControlItem<T>> items;
  final ValueChanged<T> onChanged;

  const PernitSegmentedControl({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PernitColors.border),
      ),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            Expanded(
              child: _SegmentItem<T>(
                item: items[index],
                selected: items[index].value == value,
                onTap: items[index].enabled
                    ? () => onChanged(items[index].value)
                    : null,
              ),
            ),
            if (index < items.length - 1) SizedBox(width: 4.w),
          ],
        ],
      ),
    );
  }
}

class _SegmentItem<T> extends StatelessWidget {
  final PernitSegmentedControlItem<T> item;
  final bool selected;
  final VoidCallback? onTap;

  const _SegmentItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = item.enabled;
    final foreground = !enabled
        ? PernitColors.textSubtle
        : selected
        ? PernitColors.textInverse
        : PernitColors.textStrong;

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: PernitColors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: selected && enabled
                  ? PernitColors.primary
                  : PernitColors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Badge.count(
                  count: item.badgeCount,
                  isLabelVisible: item.badgeCount > 0,
                  backgroundColor: PernitColors.danger,
                  textColor: PernitColors.textInverse,
                  alignment: AlignmentDirectional.topEnd,
                  offset: Offset(8.w, -8.h),
                  child: Icon(item.icon, size: 18, color: foreground),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    item.label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: PernitFontWeights.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
