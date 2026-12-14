import 'package:flutter/material.dart';
import '../../../../design_system/widgets/pernit_icon_disc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/permissions.dart';
import '../../../../core/errors/api_result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/localization/failure_message_localizer.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../design_system/dialogs/pernit_confirmation_dialog.dart';
import '../../../../design_system/tokens/pernit_colors.dart';
import '../../../../design_system/widgets/pernit_button.dart';
import '../../../../design_system/widgets/pernit_empty_state.dart';
import '../../../../design_system/widgets/pernit_error_view.dart';
import '../../../../design_system/feedback/pernit_feedback.dart';
import '../../../auth/presentation/bloc/auth_session_cubit.dart';
import '../../../auth/presentation/bloc/auth_session_state.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment_cubit.dart';
import '../bloc/payment_state.dart';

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
  int? _postingId;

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
            PaymentInitial() || PaymentLoading(items: []) => const Center(
              child: CircularProgressIndicator(),
            ),
            PaymentFailure(:final items) when items.isEmpty => PernitErrorView(
              message: FailureMessageLocalizer.messageForFailure(
                l10n,
                state.failure!,
              ),
              actionLabel: l10n.failureRetry,
              onRetry: () => context.read<PaymentCubit>().load(),
            ),
            _ => _buildBody(context, l10n, state),
          };
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    PaymentState state,
  ) {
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
            final payment = state.items[index];
            final auth = sl<AuthSessionCubit>().state;
            final canPost =
                auth is AuthSessionAuthenticated &&
                auth.session.user.hasPermission(Permissions.postPayment);
            return _PaymentTile(
              payment: payment,
              posting: _postingId == payment.id,
              onPost:
                  canPost &&
                      _postingId == null &&
                      payment.status == PaymentStatus.draft
                  ? () => _post(context, payment)
                  : null,
            );
          }
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Center(
              child: PernitButton(
                label: l10n.rawWorkflowLoadMore,
                icon: Icons.expand_more_rounded,
                fullWidth: false,
                isLoading: isLoadingMore,
                onPressed: isLoadingMore
                    ? null
                    : () => context.read<PaymentCubit>().loadMore(),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _post(BuildContext context, Payment payment) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showPernitConfirmationDialog(
      context: context,
      title: l10n.paymentPost,
      message: l10n.paymentPostConfirm,
      confirmLabel: l10n.paymentPost,
      cancelLabel: l10n.commonCancel,
    );
    if (!confirmed || !context.mounted || _postingId != null) return;
    setState(() => _postingId = payment.id);
    final cubit = context.read<PaymentCubit>();
    final result = await cubit.post(payment.id);
    if (!context.mounted) return;
    setState(() => _postingId = null);
    switch (result) {
      case ApiFailure(:final failure):
        showFailure(context, failure);
      case ApiSuccess():
        PernitFeedback.success(context, l10n.paymentPosted);
        await cubit.load();
    }
  }
}

class _PaymentTile extends StatelessWidget {
  final Payment payment;
  final bool posting;
  final VoidCallback? onPost;
  const _PaymentTile({
    required this.payment,
    required this.posting,
    this.onPost,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListTile(
        leading: MediaQuery.sizeOf(context).width >= 375
            ? const PernitIconDisc(Icons.account_balance_wallet_outlined)
            : null,
        title: Text(payment.paymentNo),
        subtitle: Text(
          '${l10n.paymentAmount}: ${payment.amount} | ${_typeLabel(l10n, payment.paymentType)}',
        ),
        trailing: posting
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : onPost != null
            ? TextButton(onPressed: onPost, child: Text(l10n.paymentPost))
            : Text(
                '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
                style: const TextStyle(
                  color: PernitColors.textMuted,
                  fontSize: 12,
                ),
              ),
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, PaymentType type) {
    return switch (type) {
      PaymentType.incoming => l10n.paymentIncoming,
      PaymentType.outgoing => l10n.paymentOutgoing,
    };
  }
}
