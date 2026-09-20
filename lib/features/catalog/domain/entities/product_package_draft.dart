import 'package:equatable/equatable.dart';

class ProductPackageDraft extends Equatable {
  final int productId;
  final String name;
  final String packageWeightKg;
  final bool isDefault;
  final bool isActive;

  const ProductPackageDraft({
    required this.productId,
    required this.name,
    required this.packageWeightKg,
    this.isDefault = false,
    this.isActive = true,
  });

  bool get isValid =>
      productId > 0 &&
      name.trim().isNotEmpty &&
      (double.tryParse(packageWeightKg) ?? 0) > 0;

  @override
  List<Object?> get props => [
    productId,
    name,
    packageWeightKg,
    isDefault,
    isActive,
  ];
}
