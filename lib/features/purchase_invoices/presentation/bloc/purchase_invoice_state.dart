import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/purchase_invoice.dart';

sealed class PurchaseInvoiceState extends Equatable {
  final List<PurchaseInvoice> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const PurchaseInvoiceState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class PurchaseInvoiceInitial extends PurchaseInvoiceState {
  const PurchaseInvoiceInitial();
}

final class PurchaseInvoiceLoading extends PurchaseInvoiceState {
  const PurchaseInvoiceLoading({super.items, super.page, super.hasMore});
}

final class PurchaseInvoiceLoaded extends PurchaseInvoiceState {
  const PurchaseInvoiceLoaded({required super.items, required super.page, required super.hasMore});
}

final class PurchaseInvoiceLoadingMore extends PurchaseInvoiceState {
  const PurchaseInvoiceLoadingMore({required super.items, required super.page, required super.hasMore});
}

final class PurchaseInvoiceFailure extends PurchaseInvoiceState {
  const PurchaseInvoiceFailure(Failure failure, {super.items, super.page, super.hasMore})
    : super(failure: failure);
}
