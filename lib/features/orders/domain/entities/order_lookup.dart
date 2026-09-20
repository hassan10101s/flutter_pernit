import 'package:equatable/equatable.dart';

class OrderLookup extends Equatable {
  final int id;
  final String label;
  final String? subtitle;
  final Map<String, String> metadata;

  const OrderLookup({
    required this.id,
    required this.label,
    this.subtitle,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [id, label, subtitle, metadata];
}
