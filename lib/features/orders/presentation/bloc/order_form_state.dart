import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';

sealed class OrderFormState<T> extends Equatable {
  final T? item;
  final Failure? failure;

  const OrderFormState({this.item, this.failure});

  @override
  List<Object?> get props => [item, failure];
}

final class OrderFormInitial<T> extends OrderFormState<T> {
  const OrderFormInitial();
}

final class OrderFormLoading<T> extends OrderFormState<T> {
  const OrderFormLoading();
}

final class OrderFormReady<T> extends OrderFormState<T> {
  const OrderFormReady({required super.item});
}

final class OrderFormSubmitting<T> extends OrderFormState<T> {
  const OrderFormSubmitting({super.item});
}

final class OrderFormSuccess<T> extends OrderFormState<T> {
  const OrderFormSuccess(T item) : super(item: item);
}

final class OrderFormFailure<T> extends OrderFormState<T> {
  const OrderFormFailure(Failure failure, {super.item}) : super(failure: failure);
}
