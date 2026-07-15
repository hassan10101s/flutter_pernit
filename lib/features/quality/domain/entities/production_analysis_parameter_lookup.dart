import 'package:equatable/equatable.dart';

class ProductionAnalysisParameterLookup extends Equatable {
  final int id;
  final String parameterName;
  final int productId;
  final String? normalMin;
  final String? normalMax;
  final bool isPhysical;

  const ProductionAnalysisParameterLookup({
    required this.id,
    required this.parameterName,
    required this.productId,
    this.normalMin,
    this.normalMax,
    this.isPhysical = false,
  });

  @override
  List<Object?> get props => [
    id,
    parameterName,
    productId,
    normalMin,
    normalMax,
    isPhysical,
  ];
}
