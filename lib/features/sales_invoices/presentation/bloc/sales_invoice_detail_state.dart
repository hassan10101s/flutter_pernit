import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/sales_invoice.dart';

enum SalesInvoiceDetailAction { pricing, posting }

sealed class SalesInvoiceDetailState extends Equatable {
  final SalesInvoice? invoice;
  final Failure? failure;
  final SalesInvoiceDetailAction? action;

  const SalesInvoiceDetailState({this.invoice, this.failure, this.action});

  bool get isLoading => this is SalesInvoiceDetailLoading;
  bool get isWorking => this is SalesInvoiceDetailWorking;

  @override
  List<Object?> get props => [invoice, failure, action];
}

final class SalesInvoiceDetailInitial extends SalesInvoiceDetailState {
  const SalesInvoiceDetailInitial();
}

final class SalesInvoiceDetailLoading extends SalesInvoiceDetailState {
  const SalesInvoiceDetailLoading({super.invoice});
}

final class SalesInvoiceDetailLoaded extends SalesInvoiceDetailState {
  const SalesInvoiceDetailLoaded(SalesInvoice invoice)
    : super(invoice: invoice);
}

final class SalesInvoiceDetailWorking extends SalesInvoiceDetailState {
  const SalesInvoiceDetailWorking({
    required super.invoice,
    required super.action,
  });
}

final class SalesInvoiceDetailFailure extends SalesInvoiceDetailState {
  const SalesInvoiceDetailFailure(Failure failure, {super.invoice})
    : super(failure: failure);
}
