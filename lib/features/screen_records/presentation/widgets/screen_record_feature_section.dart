import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/spacing.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_screen_detail_dialog.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/tokens/pernit_font_weights.dart';
import '../bloc/screen_records_cubit.dart';
import '../bloc/screen_records_state.dart';

typedef ScreenRecordsCubitFactory =
    ScreenRecordsCubit Function(
      PernitScreenDetailItem item,
      List<PernitScreenRecord> initialRecords,
    );

class ScreenRecordFeatureSection extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<PernitScreenDetailItem> screens;
  final ScreenRecordsCubitFactory createCubit;

  const ScreenRecordFeatureSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.screens,
    required this.createCubit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: PernitColors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: PernitColors.borderMuted),
        boxShadow: const [
          BoxShadow(
            color: PernitColors.shadowMuted,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: PernitColors.textStrong,
                        fontWeight: PernitFontWeights.bold,
                      ),
                    ),
                    verticalSpace(3),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: PernitColors.textMuted,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: PernitColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${screens.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: PernitColors.primary,
                    fontWeight: PernitFontWeights.bold,
                  ),
                ),
              ),
            ],
          ),
          verticalSpace(12),
          for (final screen in screens) ...[
            _ScreenRecordFeatureTile(item: screen, createCubit: createCubit),
            verticalSpace(8),
          ],
        ],
      ),
    );
  }
}

class _ScreenRecordFeatureTile extends StatelessWidget {
  final PernitScreenDetailItem item;
  final ScreenRecordsCubitFactory createCubit;

  const _ScreenRecordFeatureTile({
    required this.item,
    required this.createCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => createCubit(item, item.records),
      child: BlocBuilder<ScreenRecordsCubit, ScreenRecordsState>(
        builder: (context, state) {
          return _ScreenTile(item: item, state: state);
        },
      ),
    );
  }
}

class _ScreenTile extends StatelessWidget {
  final PernitScreenDetailItem item;
  final ScreenRecordsState state;

  const _ScreenTile({required this.item, required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScreenRecordsCubit>();

    return Material(
      color: PernitColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: const BorderSide(color: PernitColors.borderMuted),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: () {
          cubit.load();
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: PernitColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
            ),
            clipBehavior: Clip.antiAlias,
            builder: (_) => BlocBuilder<ScreenRecordsCubit, ScreenRecordsState>(
              bloc: cubit,
              builder: (context, state) {
                return PernitScreenDetailDialog(
                  item: item,
                  records: _recordsForState(state),
                  onAdd: cubit.addRecord,
                  onEdit: cubit.updateRecord,
                  onDelete: cubit.deleteRecord,
                  isLoading: state is ScreenRecordsLoading,
                  failureMessage: state is ScreenRecordsError
                      ? FailureMessageLocalizer.messageForFailure(
                          AppLocalizations.of(context)!,
                          state.failure,
                        )
                      : null,
                  onRetry: cubit.load,
                );
              },
            ),
          );
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: PernitColors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(9.r),
                ),
                child: Icon(item.icon, color: PernitColors.primary, size: 20.r),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: PernitColors.textStrong,
                        fontWeight: PernitFontWeights.medium,
                      ),
                    ),
                  ],
                ),
              ),
              if (state is ScreenRecordsLoading)
                SizedBox(
                  width: 20.r,
                  height: 20.r,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              else if (state is ScreenRecordsError)
                Icon(
                  Icons.error_outline,
                  color: PernitColors.danger,
                  size: 22.r,
                )
              else ...[
                if (state.records.isNotEmpty)
                  Container(
                    margin: EdgeInsetsDirectional.only(end: 6.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 7.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: PernitColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${state.records.length}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: PernitColors.primary,
                        fontWeight: PernitFontWeights.bold,
                      ),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: PernitColors.textMuted,
                  size: 22.r,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

List<PernitScreenRecord> _recordsForState(ScreenRecordsState state) {
  return state.records;
}
