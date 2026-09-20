import '../../core/di/dependency_injection.dart';
import '../../features/auth/presentation/bloc/auth_session_cubit.dart';
import '../../features/auth/presentation/bloc/auth_session_state.dart';

bool hasPermission(String permission) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasPermission(permission);
}

bool hasGroup(String group) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasGroup(group);
}

bool hasAnyGroup(Iterable<String> groups) {
  if (!sl.isRegistered<AuthSessionCubit>()) return true;
  final state = sl<AuthSessionCubit>().state;
  return state is AuthSessionAuthenticated &&
      state.session.user.hasAnyGroup(groups);
}

T? validDropdownValue<T>(T? value, Iterable<T> allowedValues) {
  if (value == null) return null;
  var matches = 0;
  for (final item in allowedValues) {
    if (item == value) {
      matches++;
    }
  }
  return matches == 1 ? value : null;
}
