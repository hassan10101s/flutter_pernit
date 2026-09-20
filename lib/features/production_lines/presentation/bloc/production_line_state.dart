import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/production_line.dart';

sealed class ProductionLineState extends Equatable {
  final List<ProductionLine> items;
  final int page;
  final bool hasMore;
  final Failure? failure;

  const ProductionLineState({
    this.items = const [],
    this.page = 1,
    this.hasMore = true,
    this.failure,
  });

  @override
  List<Object?> get props => [items, page, hasMore, failure];
}

final class ProductionLineInitial extends ProductionLineState {
  const ProductionLineInitial();
}

final class ProductionLineLoading extends ProductionLineState {
  const ProductionLineLoading({super.items, super.page, super.hasMore});
}

final class ProductionLineLoaded extends ProductionLineState {
  const ProductionLineLoaded({required super.items, required super.page, required super.hasMore});
}

final class ProductionLineLoadingMore extends ProductionLineState {
  const ProductionLineLoadingMore({required super.items, required super.page, required super.hasMore});
}

final class ProductionLineFailure extends ProductionLineState {
  const ProductionLineFailure(Failure failure, {super.items, super.page, super.hasMore})
    : super(failure: failure);
}
