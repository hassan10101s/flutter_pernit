import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';

sealed class OrderDetailsState<T> extends Equatable {
  final List<T> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const OrderDetailsState({
    this.items = const [],
    this.page = 1,
    this.hasMore = false,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class OrderDetailsInitial<T> extends OrderDetailsState<T> {
  const OrderDetailsInitial();
}

final class OrderDetailsLoading<T> extends OrderDetailsState<T> {
  const OrderDetailsLoading({super.items, super.page, super.hasMore});
}

final class OrderDetailsLoaded<T> extends OrderDetailsState<T> {
  const OrderDetailsLoaded({
    required super.items,
    required super.page,
    required super.hasMore,
  });
}

final class OrderDetailsFailure<T> extends OrderDetailsState<T> {
  const OrderDetailsFailure(
    Failure failure, {
    super.items,
    super.page,
    super.hasMore,
  }) : super(failure: failure);
}

final class OrderDetailsWorking<T> extends OrderDetailsState<T> {
  final int? activeId;

  const OrderDetailsWorking({
    this.activeId,
    required super.items,
    required super.page,
    required super.hasMore,
  });

  @override
  List<Object?> get props => [...super.props, activeId];
}
