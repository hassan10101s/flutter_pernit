import 'route_requirements.dart';

class PermissionGuard {
  final bool Function(List<String>) hasAllPermissions;
  final bool Function(List<String>) hasAnyGroup;

  const PermissionGuard(this.hasAllPermissions, this.hasAnyGroup);

  bool allows(RouteRequirement requirement) {
    final permOk = requirement.requiredPermissions.isEmpty ||
        hasAllPermissions(requirement.requiredPermissions);
    final groupOk = requirement.requiredGroups.isEmpty ||
        hasAnyGroup(requirement.requiredGroups);
    return permOk && groupOk;
  }
}
