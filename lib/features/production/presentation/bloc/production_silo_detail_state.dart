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
  final bool submitting;
  final Failure? historyFailure;
  final Failure? failure;

  const ProductionSiloDetailLoaded({
    required this.silo,
    this.layers = const [],
    this.movements = const [],
    this.submitting = false,
    this.historyFailure,
    this.failure,
  });

  ProductionSiloDetailLoaded copyWith({
    ProductionSilo? silo,
    List<SiloStockLayer>? layers,
    List<SiloMovement>? movements,
    bool? submitting,
    Failure? failure,
  }) {
    return ProductionSiloDetailLoaded(
      silo: silo ?? this.silo,
      layers: layers ?? this.layers,
      movements: movements ?? this.movements,
      submitting: submitting ?? this.submitting,
      failure: failure,
      historyFailure: historyFailure,
    );
  }

  @override
  List<Object?> get props => [
    silo,
    layers,
    movements,
    submitting,
    failure,
    historyFailure,
  ];
}

final class ProductionSiloDetailFailure extends ProductionSiloDetailState {
  final Failure failure;

  const ProductionSiloDetailFailure(this.failure);

  @override
  List<Object?> get props => [failure];
}
