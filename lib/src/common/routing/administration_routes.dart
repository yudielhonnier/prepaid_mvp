part of 'routes.dart';

class AdministrationRoute extends GoRouteData {
  const AdministrationRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const AdministrationPage();
}

class MerchantProfileRoute extends GoRouteData {
  const MerchantProfileRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const MerchantProfilePage();
}

class SalesReportRoute extends GoRouteData {
  const SalesReportRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const SalesReportPage();
}

class MerchantCatalogRoute extends GoRouteData {
  const MerchantCatalogRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const MerchantCatalogPage();
}

class CashiersRoute extends GoRouteData {
  const CashiersRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const CashierPage();
}

class AdministrationSettingsRoute extends GoRouteData {
  const AdministrationSettingsRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const SettingsPageWeb();
}

class OrdersRoute extends GoRouteData {
  const OrdersRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const OrdersPage();
}

class PendingOrdersRoute extends GoRouteData {
  const PendingOrdersRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.pendingOrders),
        ),
        body: const AddedOrderPaxPage(),
      );
}

class InvoicesRoute extends GoRouteData {
  const InvoicesRoute();

  @override
  Widget build(
    BuildContext context,
    GoRouterState state,
  ) =>
      const InvoicesPage();
}
