import 'package:equatable/equatable.dart';

class ProductPackageSpec extends Equatable {
  final int id;
  final int productId;
  final String productName;
  final String name;
  final String packageWeightKg;
  final bool isDefault;
  final bool isActive;

  const ProductPackageSpec({
    required this.id,
    required this.productId,
    required this.productName,
    required this.name,
    required this.packageWeightKg,
    required this.isDefault,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
    id,
    productId,
    productName,
    name,
    packageWeightKg,
    isDefault,
    isActive,
  ];
}
