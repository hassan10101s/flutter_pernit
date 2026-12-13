import '../../domain/entities/workflow_info.dart';

class WorkflowInfoModel {
  final String status;
  final String progressPercent;
  final Map<String, WorkflowStepModel> steps;
  final int? durationSeconds;
  final List<WorkflowActionModel> availableActions;
  final List<WorkflowBlockerModel> blockers;

  const WorkflowInfoModel({
    this.status = '',
    required this.progressPercent,
    this.steps = const {},
    this.durationSeconds,
    required this.availableActions,
    required this.blockers,
  });

  factory WorkflowInfoModel.fromJson(Map<String, dynamic> json) {
    final steps = _stepMap(json['steps']);
    final completed = steps.values.where((step) => step.completed).length;
    final calculatedProgress = steps.isEmpty
        ? '${json['progress_pct'] ?? json['progress_percent'] ?? '0'}'
        : '${(completed * 100 / steps.length).round()}';
    return WorkflowInfoModel(
      status: '${json['status'] ?? ''}',
      progressPercent: calculatedProgress,
      steps: steps,
      durationSeconds: _readInt(json['receiving_duration_seconds']),
      availableActions: _actionList(json['available_actions']),
      blockers: _blockerList(json['blockers']),
    );
  }

  WorkflowInfo toEntity() {
    return WorkflowInfo(
      status: status,
      progressPercent: progressPercent,
      steps: {
        for (final entry in steps.entries) entry.key: entry.value.toEntity(),
      },
      durationSeconds: durationSeconds,
      availableActions: [
        for (final action in availableActions) action.toEntity(),
      ],
      blockers: [for (final blocker in blockers) blocker.toEntity()],
    );
  }
}

class WorkflowStepModel {
  final bool completed;
  final DateTime? at;
  final int? actorId;
  final String? actorName;

  const WorkflowStepModel({
    required this.completed,
    this.at,
    this.actorId,
    this.actorName,
  });

  factory WorkflowStepModel.fromJson(Map<String, dynamic> json) {
    return WorkflowStepModel(
      completed: json['completed'] == true,
      at: DateTime.tryParse('${json['at'] ?? ''}'),
      actorId: _readInt(json['actor_id']),
      actorName: switch (json['actor_name']) {
        String name => name,
        _ => null,
      },
    );
  }

  WorkflowStep toEntity() => WorkflowStep(
    completed: completed,
    at: at,
    actorId: actorId,
    actorName: actorName,
  );
}

class WorkflowActionModel {
  final String code;
  final String method;
  final String url;
  final bool allowed;
  final String requiredPermission;
  final List<WorkflowBlockerModel> blockers;

  const WorkflowActionModel({
    required this.code,
    required this.method,
    required this.url,
    required this.allowed,
    required this.requiredPermission,
    required this.blockers,
  });

  factory WorkflowActionModel.fromJson(Map<String, dynamic> json) {
    return WorkflowActionModel(
      code: '${json['code'] ?? ''}',
      method: '${json['method'] ?? ''}'.toUpperCase(),
      url: '${json['url'] ?? ''}',
      allowed: json['allowed'] == true,
      requiredPermission: '${json['required_permission'] ?? ''}',
      blockers: _blockerList(json['blockers']),
    );
  }

  WorkflowAction toEntity() => WorkflowAction(
    code: code,
    method: method,
    url: url,
    allowed: allowed,
    requiredPermission: requiredPermission,
    blockers: [for (final blocker in blockers) blocker.toEntity()],
  );
}

class WorkflowBlockerModel {
  final String code;
  final String message;

  const WorkflowBlockerModel({required this.code, required this.message});

  factory WorkflowBlockerModel.fromJson(Map<String, dynamic> json) {
    return WorkflowBlockerModel(
      code: '${json['code'] ?? ''}',
      message: '${json['message'] ?? ''}',
    );
  }

  WorkflowBlocker toEntity() => WorkflowBlocker(code: code, message: message);
}

List<WorkflowActionModel> _actionList(Object? value) {
  return value is List
      ? [
          for (final item in value)
            if (item is Map<String, dynamic>)
              WorkflowActionModel.fromJson(item),
        ]
      : const [];
}

List<WorkflowBlockerModel> _blockerList(Object? value) {
  return value is List
      ? [
          for (final item in value)
            if (item is Map<String, dynamic>)
              WorkflowBlockerModel.fromJson(item),
        ]
      : const [];
}

Map<String, WorkflowStepModel> _stepMap(Object? value) {
  if (value is! Map) return const {};
  final result = <String, WorkflowStepModel>{};
  for (final entry in value.entries) {
    if (entry.value is Map) {
      result['${entry.key}'] = WorkflowStepModel.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
    }
  }
  return result;
}

int? _readInt(Object? value) => switch (value) {
  int value => value,
  String value => int.tryParse(value),
  _ => null,
};
