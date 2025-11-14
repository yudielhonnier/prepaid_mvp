part of 'routes.dart';

class InternationalRoute extends ShellRouteData {
  const InternationalRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    Widget navigator,
  ) =>
      InternationalShellPage(
        child: navigator,
      );
}

class InternationalProductsRoute extends GoRouteData {
  const InternationalProductsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const InternationalProductsPage();
}

class InternationalByGrouperRoute extends GoRouteData {
  const InternationalByGrouperRoute({
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      InternationalProductsByGrouperPage(
        grouperId,
      );
}

class InternationalCarriersRoute extends GoRouteData {
  const InternationalCarriersRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const InternationalCarrierPage();
}

class InternationalByCarrierRoute extends GoRouteData {
  const InternationalByCarrierRoute({
    required this.carrierName,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String carrierName;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      InternationalProductsByCarrierPage(carrierName);
}

class InternationalByCarrierByGrouperRoute extends GoRouteData {
  const InternationalByCarrierByGrouperRoute({
    required this.carrierName,
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String carrierName;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      InternationalProductsByCarrierByGrouperPage(
        carrierName,
        grouperId,
      );
}

class InternationalFormRoute extends GoRouteData {
  const InternationalFormRoute({required this.code});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String code;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductProviderPage(
        code: code,
        builder: (context, product) {
          return InternationalFormPage(product: product);
        },
      );
}

class SearchByCountryRoute extends GoRouteData {
  const SearchByCountryRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SearchByCountryPage();
}
