import 'package:equatable/equatable.dart';

class WorkflowInfo extends Equatable {
  final String status;
  final String progressPercent;
  final Map<String, WorkflowStep> steps;
  final int? durationSeconds;
  final List<WorkflowAction> availableActions;
  final List<WorkflowBlocker> blockers;

  const WorkflowInfo({
    this.status = '',
    required this.progressPercent,
    this.steps = const {},
    this.durationSeconds,
    required this.availableActions,
    required this.blockers,
  });

  bool allows(String actionCode) {
    return availableActions.any(
      (action) => action.code == actionCode && action.allowed,
    );
  }

  WorkflowAction? action(String actionCode) {
    for (final action in availableActions) {
      if (action.code == actionCode) {
        return action;
      }
    }
    return null;
  }

  WorkflowStep? step(String code) => steps[code];

  String? get nextIncompleteStep {
    const order = [
      'basic_information',
      'sample',
      'laboratory_tests',
      'quality_acceptance',
      'storage',
      'weight',
      'vehicle_release',
    ];
    for (final code in order) {
      if (steps[code]?.completed != true) return code;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    status,
    progressPercent,
    steps,
    durationSeconds,
    availableActions,
    blockers,
  ];
}

class WorkflowStep extends Equatable {
  final bool completed;
  final DateTime? at;
  final int? actorId;
  final String? actorName;

  const WorkflowStep({
    required this.completed,
    this.at,
    this.actorId,
    this.actorName,
  });

  @override
  List<Object?> get props => [completed, at, actorId, actorName];
}

class WorkflowAction extends Equatable {
  final String code;
  final String method;
  final String url;
  final bool allowed;
  final String requiredPermission;
  final List<WorkflowBlocker> blockers;

  const WorkflowAction({
    required this.code,
    required this.method,
    required this.url,
    required this.allowed,
    required this.requiredPermission,
    required this.blockers,
  });

  @override
  List<Object?> get props => [
    code,
    method,
    url,
    allowed,
    requiredPermission,
    blockers,
  ];
}

class WorkflowBlocker extends Equatable {
  final String code;
  final String message;

  const WorkflowBlocker({required this.code, required this.message});

  @override
  List<Object?> get props => [code, message];
}
