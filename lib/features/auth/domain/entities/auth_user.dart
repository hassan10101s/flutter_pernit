import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final List<String> groups;
  final List<String> permissions;
  final BusinessScopeDeclaration businessScope;

  const AuthUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.groups,
    this.permissions = const [],
    this.businessScope = const BusinessScopeDeclaration.disabled(),
  });

  bool hasPermission(String permission) => permissions.contains(permission);

  bool hasAllPermissions(Iterable<String> requiredPermissions) {
    return requiredPermissions.every(hasPermission);
  }

  bool hasGroup(String group) => groups.contains(group);

  bool hasAnyGroup(Iterable<String> groups) => groups.any(hasGroup);

  String get displayName {
    final fullName = '$firstName $lastName'.trim();
    return fullName.isEmpty ? username : fullName;
  }

  @override
  List<Object?> get props => [
    id,
    username,
    email,
    firstName,
    lastName,
    groups,
    permissions,
    businessScope,
  ];
}

class BusinessScopeDeclaration extends Equatable {
  final bool enabled;

  const BusinessScopeDeclaration({required this.enabled});

  const BusinessScopeDeclaration.disabled() : enabled = false;

  @override
  List<Object?> get props => [enabled];
}
