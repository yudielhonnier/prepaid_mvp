part of 'routes.dart';

class RegistrationRoute extends GoRouteData {
  const RegistrationRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const RegistrationPage();
}

class RelinkTerminalRoute extends GoRouteData {
  const RelinkTerminalRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      RelinkTerminalPage();
}
