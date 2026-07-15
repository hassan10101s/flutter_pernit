import '../../features/auth/presentation/bloc/auth_session_cubit.dart';
import '../../features/auth/presentation/bloc/auth_session_state.dart';
import 'route_requirements.dart';
import 'routes.dart';

class AuthGuard {
  final AuthSessionCubit _authSessionCubit;

  const AuthGuard(this._authSessionCubit);

  String? guard(RouteRequirement requirement) {
    if (!requirement.requiresLogin) {
      return null;
    }

    final state = _authSessionCubit.state;
    if (state is AuthSessionAuthenticated) {
      return null;
    }

    return Routes.login;
  }
}
