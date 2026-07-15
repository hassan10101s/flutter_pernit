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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: PernitColors.textStrong,
            fontWeight: PernitFontWeights.bold,
          ),
        ),
        verticalSpace(4),
        Text(
          subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: PernitColors.textMuted),
        ),
        verticalSpace(10),
        for (final screen in screens) ...[
          _ScreenRecordFeatureTile(item: screen, createCubit: createCubit),
          verticalSpace(8),
        ],
      ],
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
      color: PernitColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.r),
        side: const BorderSide(color: PernitColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        onTap: () {
          cubit.load();
          showDialog<void>(
            context: context,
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
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(item.icon, color: PernitColors.primary, size: 22.r),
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
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: PernitColors.textMuted,
                  size: 22.r,
                ),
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
