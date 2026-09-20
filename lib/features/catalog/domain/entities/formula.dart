import 'package:equatable/equatable.dart';

import 'formula_ingredient.dart';

class Formula extends Equatable {
  final int id;
  final int? productId;
  final String productName;
  final String code;
  final String name;
  final int version;
  final String batchSizeKg;
  final String status;
  final bool isDefault;
  final int? supersedesId;
  final int? createdById;
  final String? createdByName;
  final int? approvedById;
  final String? approvedByName;
  final DateTime? approvedAt;
  final List<FormulaIngredient> ingredients;
  final DateTime? createdAt;

  const Formula({
    required this.id,
    this.productId,
    this.productName = '',
    required this.code,
    required this.name,
    required this.version,
    required this.batchSizeKg,
    required this.status,
    required this.isDefault,
    this.supersedesId,
    this.createdById,
    this.createdByName,
    this.approvedById,
    this.approvedByName,
    this.approvedAt,
    this.ingredients = const [],
    this.createdAt,
  });

  bool get isDraft => status == 'draft';
  bool get isApproved => status == 'approved';

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    code,
    name,
    version,
    batchSizeKg,
    status,
    isDefault,
    supersedesId,
    createdById,
    createdByName,
    approvedById,
    approvedByName,
    approvedAt,
    ingredients,
    createdAt,
  ];
}
