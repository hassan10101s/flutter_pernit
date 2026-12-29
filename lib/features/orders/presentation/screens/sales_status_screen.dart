import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../domain/entities/sales_order.dart';
import '../bloc/sales_status_cubit.dart';
import '../bloc/order_action_state.dart';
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

class _SalesStatusView extends StatelessWidget {
  const _SalesStatusView({required this.orderId});
  final int orderId;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<SalesStatusCubit, OrderActionState<SalesOrder>>(
      builder: (context, state) {
        final order = state.item;
        if (state is OrderActionLoading<SalesOrder> && order == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (order == null) {
          return _ErrorScaffold(
            title: l10n.salesOrderStatusTitle,
            message: l10n.failureUnknown,
            onRetry: () => context.read<SalesStatusCubit>().load(orderId),
          );
        }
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
                if (order.status == 'draft')
                  Padding(
                    padding: EdgeInsets.only(top: 16.h),
                    child: Text(l10n.whWaiting),
                  ),
              ],
            ),
          ),
        );
      },
    );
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
