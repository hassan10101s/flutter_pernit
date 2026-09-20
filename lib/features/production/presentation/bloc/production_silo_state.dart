import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../production/domain/entities/production_silo.dart';

sealed class ProductionSiloState extends Equatable {
  final List<ProductionSilo> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const ProductionSiloState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class ProductionSiloInitial extends ProductionSiloState {
  const ProductionSiloInitial();
}

final class ProductionSiloLoading extends ProductionSiloState {
  const ProductionSiloLoading({super.items, super.page, super.hasMore});
}

final class ProductionSiloLoaded extends ProductionSiloState {
  const ProductionSiloLoaded({required super.items, required super.page, required super.hasMore});
}

final class ProductionSiloLoadingMore extends ProductionSiloState {
  const ProductionSiloLoadingMore({required super.items, required super.page, required super.hasMore});
}

final class ProductionSiloFailure extends ProductionSiloState {
  const ProductionSiloFailure(Failure failure, {super.items, super.page, super.hasMore})
    : super(failure: failure);
}
