import 'route_requirements.dart';
import 'routes.dart';

class AuthGuard {
  final bool Function() isAuthenticated;

  const AuthGuard(this.isAuthenticated);

  String? guard(RouteRequirement requirement) {
    if (!requirement.requiresLogin) {
      return null;
    }

    if (isAuthenticated()) {
      return null;
    }

    return Routes.login;
  }
}
