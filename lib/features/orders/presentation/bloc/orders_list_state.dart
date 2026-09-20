import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';

sealed class OrdersListState<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const OrdersListState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class OrdersListInitial<T> extends OrdersListState<T> {
  const OrdersListInitial();
}

final class OrdersListLoading<T> extends OrdersListState<T> {
  const OrdersListLoading({super.items, super.page, super.hasMore});
}

final class OrdersListLoaded<T> extends OrdersListState<T> {
  const OrdersListLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrdersListLoadingMore<T> extends OrdersListState<T> {
  const OrdersListLoadingMore({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrdersListDeleting<T> extends OrdersListState<T> {
  final int deletingId;

  const OrdersListDeleting({
    required this.deletingId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, deletingId];
}

final class OrdersListFailure<T> extends OrdersListState<T> {
  const OrdersListFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}
