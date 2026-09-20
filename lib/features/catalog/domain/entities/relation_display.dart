import 'package:equatable/equatable.dart';

class RelationDisplay extends Equatable {
  final int id;
  final String label;
  final String? code;

  const RelationDisplay({required this.id, required this.label, this.code});

  @override
  List<Object?> get props => [id, label, code];
}
