part of 'routes.dart';

class WirelessRoute extends ShellRouteData {
  const WirelessRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    Widget navigator,
  ) =>
      WirelessShellPage(
        child: navigator,
      );
}

class WirelessProductsRoute extends GoRouteData {
  const WirelessProductsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WirelessProductsPage();
}

class WirelessByGrouperRoute extends GoRouteData {
  const WirelessByGrouperRoute({
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      WirelessProductsByGrouperPage(
        grouperId,
      );
}

class WirelessCarriersRoute extends GoRouteData {
  const WirelessCarriersRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const WirelessCarrierPage();
}

class WirelessByCarrierRoute extends GoRouteData {
  const WirelessByCarrierRoute({
    required this.carrierName,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String carrierName;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      WirelessProductsByCarrierPage(carrierName);
}

class WirelessByCarrierByGrouperRoute extends GoRouteData {
  const WirelessByCarrierByGrouperRoute({
    required this.carrierName,
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String carrierName;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      WirelessProductsByCarrierByGrouperPage(
        carrierName,
        grouperId,
      );
}

class WirelessFormRoute extends GoRouteData {
  const WirelessFormRoute({required this.code});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String code;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductProviderPage(
        code: code,
        builder: (context, product) {
          return WirelessFormPage(product: product);
        },
      );
}
