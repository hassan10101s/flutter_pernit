import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../tokens/pernit_colors.dart';

class PernitLoadingList extends StatelessWidget {
  final int itemCount;

  const PernitLoadingList({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      padding: EdgeInsets.all(16.r),
      itemBuilder: (context, index) => _LoadingTile(),
    );
  }
}

class _LoadingTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100.h,
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: PernitColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: PernitColors.shadowSoft,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LoadingLine(widthFactor: 0.45, height: 14.h),
          SizedBox(height: 8.h),
          _LoadingLine(widthFactor: 0.78, height: 12.h),
          SizedBox(height: 8.h),
          _LoadingLine(widthFactor: 1, height: 10.h),
        ],
      ),
    );
  }
}

class _LoadingLine extends StatelessWidget {
  final double widthFactor;
  final double height;

  const _LoadingLine({required this.widthFactor, required this.height});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: PernitColors.border.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }
}
