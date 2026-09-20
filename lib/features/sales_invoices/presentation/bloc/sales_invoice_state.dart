import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/sales_invoice.dart';

sealed class SalesInvoiceState extends Equatable {
  final List<SalesInvoice> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const SalesInvoiceState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class SalesInvoiceInitial extends SalesInvoiceState {
  const SalesInvoiceInitial();
}

final class SalesInvoiceLoading extends SalesInvoiceState {
  const SalesInvoiceLoading({super.items, super.page, super.hasMore});
}

final class SalesInvoiceLoaded extends SalesInvoiceState {
  const SalesInvoiceLoaded({required super.items, required super.page, required super.hasMore});
}

final class SalesInvoiceLoadingMore extends SalesInvoiceState {
  const SalesInvoiceLoadingMore({required super.items, required super.page, required super.hasMore});
}

final class SalesInvoiceFailure extends SalesInvoiceState {
  const SalesInvoiceFailure(Failure failure, {super.items, super.page, super.hasMore})
    : super(failure: failure);
}
