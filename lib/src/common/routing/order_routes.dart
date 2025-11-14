part of 'routes.dart';

class OrderRoute extends GoRouteData {
  const OrderRoute({required this.ticket});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String ticket;

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      OrderPage(
        ticket: ticket,
      );
}
