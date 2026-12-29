import 'package:equatable/equatable.dart';

class ProductionOrderLookup extends Equatable {
  final String? lineName;
  final int id;
  final String orderNo;
  final String? formulaName;
  final String? status;
  final String? totalTons;
  final int productId;

  const ProductionOrderLookup({
    this.lineName,
    required this.id,
    required this.orderNo,
    this.formulaName,
    this.status,
    this.totalTons,
    this.productId = 0,
  });

  @override
  List<Object?> get props => [
    lineName,
    id,
    orderNo,
    formulaName,
    status,
    totalTons,
    productId,
  ];
}
