import 'package:equatable/equatable.dart';

class ProductFormulaSummary extends Equatable {
  final int id;
  final String code;
  final String name;
  final int version;
  final String status;
  final bool isDefault;

  const ProductFormulaSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.version,
    required this.status,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [id, code, name, version, status, isDefault];
}
