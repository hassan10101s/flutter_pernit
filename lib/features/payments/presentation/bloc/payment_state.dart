import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/payment.dart';

sealed class PaymentState extends Equatable {
  final List<Payment> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const PaymentState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class PaymentInitial extends PaymentState {
  const PaymentInitial();
}

final class PaymentLoading extends PaymentState {
  const PaymentLoading({super.items, super.page, super.hasMore});
}

final class PaymentLoaded extends PaymentState {
  const PaymentLoaded({required super.items, required super.page, required super.hasMore});
}

final class PaymentLoadingMore extends PaymentState {
  const PaymentLoadingMore({required super.items, required super.page, required super.hasMore});
}

final class PaymentFailure extends PaymentState {
  const PaymentFailure(Failure failure, {super.items, super.page, super.hasMore})
    : super(failure: failure);
}
