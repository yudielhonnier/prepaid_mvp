part of 'routes.dart';

class TollProductsRoute extends GoRouteData {
  const TollProductsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const TollProductsPage();
}

class TollProductsByGrouperRoute extends GoRouteData {
  const TollProductsByGrouperRoute({
    required this.grouperId,
  });

  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      TollProductsByGrouperPage(
        grouperId,
      );
}

class TollFormRoute extends GoRouteData {
  const TollFormRoute({required this.code});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String code;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProductProviderPage(
      code: code,
      builder: (context, product) {
        return TollFormPage(product: product);
      },
    );
  }
}
