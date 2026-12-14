import 'package:equatable/equatable.dart';

class DowntimeRecord extends Equatable {
  final int id;
  final String operatorName;
  final String category;
  final String reason;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int? durationSeconds;

  const DowntimeRecord({
    required this.id,
    this.operatorName = '',
    required this.category,
    required this.reason,
    required this.startedAt,
    this.endedAt,
    this.durationSeconds,
  });

  @override
  List<Object?> get props => [
    id,
    operatorName,
    category,
    reason,
    startedAt,
    endedAt,
    durationSeconds,
  ];
}
