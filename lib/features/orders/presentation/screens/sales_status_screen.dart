import '../../../../design_system/status_indicators/order_status_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../../design_system/utils/permission_helpers.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/sales_order.dart';
import '../bloc/sales_status_cubit.dart';
import '../bloc/order_action_state.dart';
import '../widgets/helpers.dart';
import '../widgets/entity_card.dart';

class SalesStatusScreen extends StatelessWidget {
  final int orderId;

  const SalesStatusScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SalesStatusCubit>()..load(orderId),
      child: _SalesStatusView(orderId: orderId),
    );
  }
}

class _SalesStatusView extends StatefulWidget {
  final int orderId;

  const _SalesStatusView({required this.orderId});

  @override
  State<_SalesStatusView> createState() => _SalesStatusViewState();
}

class _SalesStatusViewState extends State<_SalesStatusView> {
  static const _statuses = [
    'draft',
    'confirmed',
    'loading',
    'completed',
    'partial',
    'cancelled',
  ];

  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<SalesStatusCubit, OrderActionState<SalesOrder>>(
      listener: (context, state) {
        if (state is OrderActionSuccess<SalesOrder>) {
          showText(
            context,
            l10n.salesOrderStatusSuccess,
            tone: PernitFeedbackTone.success,
          );
        } else if (state.failure != null) {
          showFailure(context, state.failure!);
        }
      },
      builder: (context, state) {
        final order = state.item;
        final isSubmitting = state is OrderActionSubmitting<SalesOrder>;
        if (state is OrderActionLoading<SalesOrder> && order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (order == null) {
          return _ErrorScaffold(
            title: l10n.salesOrderStatusTitle,
            message: l10n.failureUnknown,
            onRetry: () =>
                context.read<SalesStatusCubit>().load(widget.orderId),
          );
        }
        _selectedStatus ??= validDropdownValue(order.status, _statuses);

        return Scaffold(
          appBar: AppBar(title: Text(l10n.salesOrderStatusTitle)),
          body: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EntityCard(
                  title: order.orderNo,
                  subtitle: order.customerName,
                  leading: Icons.point_of_sale_outlined,
                  badge: StatusBadge(status: order.status),
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: validDropdownValue(_selectedStatus, _statuses),
                  decoration: InputDecoration(
                    labelText: l10n.salesOrderStatusCurrent,
                  ),
                  items: [
                    for (final status in _statuses)
                      DropdownMenuItem(
                        value: status,
                        child: Text(
                          orderStatusLabel(
                            AppLocalizations.of(context)!,
                            status,
                          ),
                        ),
                      ),
                  ],
                  onChanged: isSubmitting
                      ? null
                      : (value) => setState(() => _selectedStatus = value),
                ),
                SizedBox(height: 20.h),
                PernitButton(
                  label: l10n.salesOrderStatusUpdate,
                  icon: Icons.save_outlined,
                  isLoading: isSubmitting,
                  onPressed: isSubmitting ? null : _submit,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    final status = _selectedStatus;
    if (status == null) {
      showText(
        context,
        AppLocalizations.of(context)!.commonFieldRequired,
        tone: PernitFeedbackTone.error,
      );
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    if (await confirm(
      context,
      l10n.salesOrderStatusConfirm(orderStatusLabel(l10n, status)),
    )) {
      if (!mounted) {
        return;
      }
      await context.read<SalesStatusCubit>().updateStatus(
        widget.orderId,
        status,
      );
    }
  }
}

class _ErrorScaffold extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;

  const _ErrorScaffold({
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(20.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              SizedBox(height: 12.h),
              PernitButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                fullWidth: false,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
