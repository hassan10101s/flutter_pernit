sealed class RouteArgs {
  const RouteArgs();
}

class IntRouteArg extends RouteArgs {
  final int value;
  const IntRouteArg(this.value);
}

class StringRouteArg extends RouteArgs {
  final String value;
  const StringRouteArg(this.value);
}

class TypedRouteArgs<T> extends RouteArgs {
  final T value;
  const TypedRouteArgs(this.value);
}
