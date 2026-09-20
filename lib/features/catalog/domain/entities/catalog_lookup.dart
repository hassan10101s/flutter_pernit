import 'package:equatable/equatable.dart';

class CatalogLookup extends Equatable {
  final int id;
  final String label;
  final String? subtitle;

  const CatalogLookup({required this.id, required this.label, this.subtitle});

  @override
  List<Object?> get props => [id, label, subtitle];
}
