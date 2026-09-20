import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment_cubit.dart';
import '../bloc/payment_state.dart';
import 'payment_form_screen.dart';

class PaymentListScreen extends StatelessWidget {
  const PaymentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PaymentCubit>()..load(),
      child: const _PaymentListView(),
    );
  }
}

class _PaymentListView extends StatefulWidget {
  const _PaymentListView();

  @override
  State<_PaymentListView> createState() => _PaymentListViewState();
}

class _PaymentListViewState extends State<_PaymentListView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<PaymentCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentsTitle)),
      body: BlocConsumer<PaymentCubit, PaymentState>(
        listener: (context, state) {
          if (state.failure != null) showFailure(context, state.failure!);
        },
        builder: (context, state) {
          return switch (state) {
            PaymentInitial() || PaymentLoading(items: []) =>
              const Center(child: CircularProgressIndicator()),
            PaymentFailure(:final items) when items.isEmpty =>
              PernitErrorView(
                message: FailureMessageLocalizer.messageForFailure(l10n, state.failure!),
                actionLabel: l10n.failureRetry,
                onRetry: () => context.read<PaymentCubit>().load(),
              ),
            _ => _buildBody(context, l10n, state),
          };
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'addPayment',
        onPressed: () => _showPaymentForm(context),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n, PaymentState state) {
    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async => context.read<PaymentCubit>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(12.r),
          children: [
            PernitEmptyState(
              icon: Icons.payments_outlined,
              message: l10n.emptyPayments,
            ),
          ],
        ),
      );
    }
    final isLoadingMore = state is PaymentLoadingMore;
    return RefreshIndicator(
      onRefresh: () async => context.read<PaymentCubit>().load(),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.all(12.r),
        itemCount: state.items.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < state.items.length) {
            return _PaymentTile(payment: state.items[index]);
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: PernitButton(
                label: l10n.rawWorkflowLoadMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: isLoadingMore,
                onPressed: isLoadingMore ? null : () => context.read<PaymentCubit>().loadMore(),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showPaymentForm(BuildContext context) {
    Navigator.of(context).push<Payment>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PaymentCubit>(),
          child: const PaymentFormScreen(),
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;
  const _PaymentTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        title: Text(payment.paymentNo),
        subtitle: Text(
          '${l10n.paymentAmount}: ${payment.amount} | ${_typeLabel(l10n, payment.paymentType)}',
        ),
        trailing: Text(
          '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
          style: const TextStyle(color: PernitColors.textMuted, fontSize: 12),
        ),
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, PaymentType type) {
    return switch (type) {
      PaymentType.incoming => l10n.purchaseInvoiceAmount,
      PaymentType.outgoing => l10n.paymentAmount,
    };
  }
}
