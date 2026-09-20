import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';

sealed class OrderActionState<T> extends Equatable {
  final T? item;
  final Failure? failure;

  const OrderActionState({this.item, this.failure});

  @override
  List<Object?> get props => [item, failure];
}

final class OrderActionInitial<T> extends OrderActionState<T> {
  const OrderActionInitial();
}

final class OrderActionLoading<T> extends OrderActionState<T> {
  const OrderActionLoading();
}

final class OrderActionReady<T> extends OrderActionState<T> {
  const OrderActionReady(T item) : super(item: item);
}

final class OrderActionSubmitting<T> extends OrderActionState<T> {
  const OrderActionSubmitting(T item) : super(item: item);
}

final class OrderActionSuccess<T> extends OrderActionState<T> {
  const OrderActionSuccess(T item) : super(item: item);
}

final class OrderActionFailure<T> extends OrderActionState<T> {
  const OrderActionFailure(Failure failure, {super.item})
    : super(failure: failure);
}
