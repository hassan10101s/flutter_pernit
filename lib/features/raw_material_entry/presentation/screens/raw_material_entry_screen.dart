import '../../../../design_system/widgets/pernit_segmented_control.dart';
import '../../../orders/domain/warehouse.dart';
import '../../../orders/presentation/screens/warehouse_tasks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_floating_action_button.dart';
import '../bloc/raw_material_entry_cubit.dart';
import '../bloc/raw_material_entry_state.dart';
import '../widgets/raw_material_entry_content.dart';
import '../widgets/raw_material_entry_form.dart';
import '../widgets/raw_material_entry_status_filter_bar.dart';

class RawMaterialEntryScreen extends StatefulWidget {
  const RawMaterialEntryScreen({super.key});
  @override
  State<RawMaterialEntryScreen> createState() => _GateState();
}

class _GateState extends State<RawMaterialEntryScreen> {
  bool products = false, bulk = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.r, 12.r, 16.r, 8.r),
          child: PernitSegmentedControl<bool>(
            value: products,
            items: [
              PernitSegmentedControlItem(
                value: false,
                icon: Icons.grain_rounded,
                label: l.gateRaw,
              ),
              PernitSegmentedControlItem(
                value: true,
                icon: Icons.inventory_2_outlined,
                label: l.gateProducts,
              ),
            ],
            onChanged: (v) => setState(() => products = v),
          ),
        ),
        if (!products)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.r),
            child: PernitSegmentedControl<bool>(
              value: bulk,
              items: [
                PernitSegmentedControlItem(
                  value: false,
                  icon: Icons.local_shipping_outlined,
                  label: l.gateIncoming,
                ),
                PernitSegmentedControlItem(
                  value: true,
                  icon: Icons.outbox_outlined,
                  label: l.gateBulk,
                ),
              ],
              onChanged: (v) => setState(() => bulk = v),
            ),
          ),
        Expanded(
          child: products || bulk
              ? WarehouseTasksPanel(
                  loads: true,
                  gateList: products
                      ? WarehouseList.products
                      : WarehouseList.raw,
                )
              : const _Incoming(),
        ),
      ],
    );
  }
}

class _Incoming extends StatelessWidget {
  const _Incoming();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RawMaterialEntryCubit>()..load(),
      child: const _RawMaterialEntryView(),
    );
  }
}

class _RawMaterialEntryView extends StatelessWidget {
  const _RawMaterialEntryView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RawMaterialEntryCubit, RawMaterialEntryState>(
      listener: (context, state) {
        if (state is RawMaterialEntrySubmitSuccess) {
          PernitFeedback.success(context, l10n.entrySubmitSuccess);
        } else if (state is RawMaterialEntrySubmitError) {
          final message = FailureMessageLocalizer.messageForFailure(
            AppLocalizations.of(context)!,
            state.failure,
          );
          PernitFeedback.error(context, message);
        }
      },
      builder: (context, state) {
        final cubit = context.read<RawMaterialEntryCubit>();
        final isSubmitting = state is RawMaterialEntrySubmitting;

        return ColoredBox(
          color: PernitColors.background,
          child: Stack(
            children: [
              RefreshIndicator(
                onRefresh: cubit.load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, 96.r),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 1100.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          RawMaterialEntryStatusFilterBar(
                            selectedStatus: state.selectedStatus,
                            selectedDatePreset: cubit.datePreset,
                            onStatusSelected: cubit.selectStatus,
                            onDatePresetSelected: cubit.selectDatePreset,
                            onCustomDateSelected: () =>
                                _selectCustomDate(context, cubit),
                          ),
                          SizedBox(height: 12.h),
                          RawMaterialEntryContent(
                            state: state,
                            onRetry: cubit.load,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 16.w,
                bottom: 16.h,
                child: PernitFloatingActionButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.entrySubmit,
                  heroTag: 'raw-material-entry-add',
                  onPressed: isSubmitting
                      ? null
                      : () => _openEntrySheet(context, cubit),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _selectCustomDate(
    BuildContext context,
    RawMaterialEntryCubit cubit,
  ) async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 7)),
        end: now,
      ),
    );
    if (range != null && context.mounted) {
      await cubit.selectCustomDateRange(range.start, range.end);
    }
  }

  Future<void> _openEntrySheet(
    BuildContext context,
    RawMaterialEntryCubit cubit,
  ) {
    if (cubit.state is! RawMaterialEntryLoading &&
        cubit.state is! RawMaterialEntryLookupsRefreshing) {
      cubit.refreshLookups();
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: PernitColors.transparent,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: PernitColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.r),
              child: BlocBuilder<RawMaterialEntryCubit, RawMaterialEntryState>(
                bloc: cubit,
                builder: (context, state) => RawMaterialEntryForm(
                  lookups: state.lookups,
                  isSubmitting: state is RawMaterialEntrySubmitting,
                  isRefreshingLookups:
                      state is RawMaterialEntryLookupsRefreshing ||
                      state is RawMaterialEntryLoading,
                  onRefreshLookups: cubit.refreshLookups,
                  onSubmit: (draft) {
                    Navigator.of(sheetContext).pop();
                    cubit.submit(draft);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
