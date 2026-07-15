import '../../features/auth/presentation/bloc/auth_session_cubit.dart';
import '../../features/auth/presentation/bloc/auth_session_state.dart';
import 'route_requirements.dart';

class PermissionGuard {
  final AuthSessionCubit _authSessionCubit;

  const PermissionGuard(this._authSessionCubit);

  bool allows(RouteRequirement requirement) {
    if (requirement.requiredPermissions.isEmpty) {
      return true;
    }

    final state = _authSessionCubit.state;
    if (state is! AuthSessionAuthenticated) {
      return false;
    }

    return state.session.user.hasAllPermissions(
      requirement.requiredPermissions,
    );
  }
}
