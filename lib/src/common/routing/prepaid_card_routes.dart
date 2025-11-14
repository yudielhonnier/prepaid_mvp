part of 'routes.dart';

class PrepaidCardsRoute extends ShellRouteData {
  const PrepaidCardsRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    Widget navigator,
  ) =>
      PrepaidCardsShellPage(
        child: navigator,
      );
}

class PrepaidCardProductsByGrouperRouteByPinless extends GoRouteData {
  const PrepaidCardProductsByGrouperRouteByPinless({
    required this.category,
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final int category;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PrepaidCardsProductsByGrouperPage(
        grouperId,
        ProductCategory.values[category],
      );
}

class PrepaidCardProductsByGrouperRouteByPhoneCard extends GoRouteData {
  const PrepaidCardProductsByGrouperRouteByPhoneCard({
    required this.category,
    required this.grouperId,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final int category;
  final int grouperId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PrepaidCardsProductsByGrouperPage(
        grouperId,
        ProductCategory.values[category],
      );
}

class PrepaidCardsFormRoute extends GoRouteData {
  const PrepaidCardsFormRoute({required this.code});

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String code;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProductProviderPage(
        code: code,
        builder: (context, product) {
          return PrepaidCardsFormPage(product: product);
        },
      );
}

class PrepaidCardsPinlessRoute extends GoRouteData {
  const PrepaidCardsPinlessRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PrepaidCardsPinlessPage();
}

class PrepaidCardsByPinlessRoute extends GoRouteData {
  const PrepaidCardsByPinlessRoute({
    required this.pinless,
  });

  static final GlobalKey<NavigatorState> $parentNavigatorKey = rootNavigatorKey;
  final String pinless;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      InternationalProductsByCarrierPage(pinless);
}

class PrepaidCardsPhoneCardRoute extends GoRouteData {
  const PrepaidCardsPhoneCardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PrepaidCardsPhoneCardPage();
}

class PrepaidCardProductsRouteByPinless extends GoRouteData {
  const PrepaidCardProductsRouteByPinless({
    required this.category,
  });

  final int category;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PrepaidCardsProductsPage(
        ProductCategory.values[category],
      );
}

class PrepaidCardProductsRouteByPhoneCard extends GoRouteData {
  const PrepaidCardProductsRouteByPhoneCard({
    required this.category,
  });

  final int category;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PrepaidCardsProductsPage(
        ProductCategory.values[category],
      );
}
