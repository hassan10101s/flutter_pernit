import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/production_silo.dart';

sealed class ProductionSiloDetailState extends Equatable {
  const ProductionSiloDetailState();

  @override
  List<Object?> get props => [];
}

final class ProductionSiloDetailInitial extends ProductionSiloDetailState {
  const ProductionSiloDetailInitial();
}

final class ProductionSiloDetailLoading extends ProductionSiloDetailState {
  final Failure? failure;

  const ProductionSiloDetailLoading({this.failure});

  @override
  List<Object?> get props => [failure];
}

final class ProductionSiloDetailLoaded extends ProductionSiloDetailState {
  final ProductionSilo silo;
  final List<SiloStockLayer> layers;
  final List<SiloMovement> movements;
  final int layersPage;
  final int movementsPage;
  final bool layersHasMore;
  final bool movementsHasMore;
  final bool layersLoading;
  final bool movementsLoading;
  final bool submitting;
  final Failure? failure;

  const ProductionSiloDetailLoaded({
    required this.silo,
    this.layers = const [],
    this.movements = const [],
    this.layersPage = 1,
    this.movementsPage = 1,
    this.layersHasMore = true,
    this.movementsHasMore = true,
    this.layersLoading = false,
    this.movementsLoading = false,
    this.submitting = false,
    this.failure,
  });

  ProductionSiloDetailLoaded copyWith({
    ProductionSilo? silo,
    List<SiloStockLayer>? layers,
    List<SiloMovement>? movements,
    int? layersPage,
    int? movementsPage,
    bool? layersHasMore,
    bool? movementsHasMore,
    bool? layersLoading,
    bool? movementsLoading,
    bool? submitting,
    Failure? failure,
  }) {
    return ProductionSiloDetailLoaded(
      silo: silo ?? this.silo,
      layers: layers ?? this.layers,
      movements: movements ?? this.movements,
      layersPage: layersPage ?? this.layersPage,
      movementsPage: movementsPage ?? this.movementsPage,
      layersHasMore: layersHasMore ?? this.layersHasMore,
      movementsHasMore: movementsHasMore ?? this.movementsHasMore,
      layersLoading: layersLoading ?? this.layersLoading,
      movementsLoading: movementsLoading ?? this.movementsLoading,
      submitting: submitting ?? this.submitting,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    silo,
    layers,
    movements,
    layersPage,
    movementsPage,
    layersHasMore,
    movementsHasMore,
    layersLoading,
    movementsLoading,
    submitting,
    failure,
  ];
}

final class ProductionSiloDetailFailure extends ProductionSiloDetailState {
  final Failure failure;

  const ProductionSiloDetailFailure(this.failure);

  @override
  List<Object?> get props => [failure];
}
