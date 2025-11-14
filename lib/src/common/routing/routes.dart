import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/cashier_page.dart';
import 'package:prepaid/src/features/administration/catalog/presentation/catalog_page.dart';
import 'package:prepaid/src/features/administration/invoices/presentation/invoices_page.dart';
import 'package:prepaid/src/features/administration/order/presentation/added_order_pax/added_order_pax_page.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_page.dart';
import 'package:prepaid/src/features/administration/presentation/administration_page.dart';
import 'package:prepaid/src/features/administration/profile/presentation/profile_page.dart';
import 'package:prepaid/src/features/administration/sales_report/presentation/sales_report_page.dart';
import 'package:prepaid/src/features/get_started/get_started_page.dart';
import 'package:prepaid/src/features/home/presentation/home_page.dart';
import 'package:prepaid/src/features/initialization/initialization_page.dart';
import 'package:prepaid/src/features/login/presentation/login_page.dart';
import 'package:prepaid/src/features/not_found/not_found_page.dart';
import 'package:prepaid/src/features/orders/presentation/order_page.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/bill_payment_form_page.dart';
import 'package:prepaid/src/features/products/bill_payments/billers/presentation/bill_payments_page.dart';
import 'package:prepaid/src/features/products/common/presentation/product_provider_page.dart';
import 'package:prepaid/src/features/products/iternationals_topups/international_form_page.dart';
import 'package:prepaid/src/features/products/iternationals_topups/international_page.dart';
import 'package:prepaid/src/features/products/iternationals_topups/search_by_country/search_by_country_page.dart';
import 'package:prepaid/src/features/products/prepaid_cards/prepaid_cards_form_page.dart';
import 'package:prepaid/src/features/products/prepaid_cards/prepaid_cards_page.dart';
import 'package:prepaid/src/features/products/prepaid_cards/prepaid_cards_page.dart';
import 'package:prepaid/src/features/products/search/search_page.dart';
import 'package:prepaid/src/features/products/tolls/tolls_form_page.dart';
import 'package:prepaid/src/features/products/tolls/tolls_page.dart';
import 'package:prepaid/src/features/products/wireless_topups/wireless_form_page.dart';
import 'package:prepaid/src/features/products/wireless_topups/wireless_page.dart';
import 'package:prepaid/src/features/registration/presentation/registration_page.dart';
import 'package:prepaid/src/features/relink_terminal/presentation/relink_terminal_page.dart';
import 'package:prepaid/src/features/settings/presentation/settings_page.dart';
import 'package:prepaid/src/features/settings/presentation/settings_page_web.dart';

part 'administration_routes.dart';
part 'login_routes.dart';
part 'international_routes.dart';
part 'misc_routes.dart';
part 'order_routes.dart';
// part 'prepaid_card_routes.dart';
part 'prepaid_card_routes.dart';
part 'registration_routes.dart';
part 'routes.g.dart';
part 'toll_routes.dart';
part 'wireless_routes.dart';

// HOME PAGES

final rootNavigatorKey = GlobalKey<NavigatorState>();

@TypedShellRoute<InititializationShellRoute>(
  routes: [
    TypedGoRoute<HomeRoute>(
      path: '/',
      routes: [
        TypedGoRoute<RegistrationRoute>(
          path: 'register',
        ),
        TypedGoRoute<RelinkTerminalRoute>(
          path: 'relink-terminal',
        ),
        TypedGoRoute<SettingsRoute>(
          path: 'settings',
        ),
        TypedGoRoute<SearchRoute>(
          path: 'search',
        ),
        TypedGoRoute<OrderRoute>(
          path: 'order/:ticket',
        ),
        TypedGoRoute<AdministrationRoute>(
          path: 'administration',
          routes: [
            TypedGoRoute<MerchantProfileRoute>(
              path: 'profile',
              routes: [
                TypedGoRoute<InvoicesRoute>(
                  path: 'invoices',
                ),
              ],
            ),
            TypedGoRoute<SalesReportRoute>(
              path: 'sales-report',
            ),
            TypedGoRoute<MerchantCatalogRoute>(
              path: 'catalog',
            ),
            TypedGoRoute<AdministrationSettingsRoute>(
              path: 'administration-settings',
            ),
            TypedGoRoute<OrdersRoute>(
              path: 'orders',
            ),
            TypedGoRoute<PendingOrdersRoute>(
              path: 'pending-orders',
            ),
            TypedGoRoute<CashiersRoute>(
              path: 'cashiers',
            ),
          ],
        ),
        // Wireless
        TypedGoRoute<WirelessFormRoute>(
          path: 'wireless/form/:code',
        ),
        TypedShellRoute<WirelessRoute>(
          routes: [
            TypedGoRoute<WirelessCarriersRoute>(
              path: 'wireless/carriers',
              routes: [
                TypedGoRoute<WirelessByCarrierRoute>(
                  path: ':carrierName',
                  routes: [
                    TypedGoRoute<WirelessByCarrierByGrouperRoute>(
                      path: ':grouperId',
                    ),
                  ],
                ),
              ],
            ),
            TypedGoRoute<WirelessProductsRoute>(
              path: 'wireless/products',
              routes: [
                TypedGoRoute<WirelessByGrouperRoute>(
                  path: ':grouperId',
                ),
              ],
            ),
          ],
        ),
        // International
        TypedGoRoute<InternationalFormRoute>(
          path: 'international/form/:code',
        ),
        TypedShellRoute<InternationalRoute>(
          routes: [
            TypedGoRoute<InternationalCarriersRoute>(
              path: 'international/carriers',
              routes: [
                TypedGoRoute<InternationalByCarrierRoute>(
                  path: ':carrierName',
                  routes: [
                    TypedGoRoute<InternationalByCarrierByGrouperRoute>(
                      path: ':grouperId',
                    ),
                  ],
                ),
              ],
            ),
            TypedGoRoute<InternationalProductsRoute>(
              path: 'international/products',
              routes: [
                TypedGoRoute<InternationalByGrouperRoute>(
                  path: ':grouperId',
                ),
              ],
            ),
          ],
        ),
        // Prepaid cards
        TypedGoRoute<PrepaidCardsFormRoute>(
          path: 'prepaid_cards/form/:code',
        ),
        TypedShellRoute<PrepaidCardsRoute>(
          routes: [
            TypedGoRoute<PrepaidCardsPinlessRoute>(
              path: 'prepaid_cards/pinless',
              routes: [
                TypedGoRoute<PrepaidCardProductsRouteByPinless>(
                  path: ':category',
                  routes: [
                    TypedGoRoute<PrepaidCardProductsByGrouperRouteByPinless>(
                      path: ':grouperId',
                    ),
                  ],
                ),
              ],
            ),
            TypedGoRoute<PrepaidCardsPhoneCardRoute>(
              path: 'prepaid_cards/phone_card',
              routes: [
                TypedGoRoute<PrepaidCardProductsRouteByPhoneCard>(
                  path: ':category',
                  routes: [
                    TypedGoRoute<PrepaidCardProductsByGrouperRouteByPhoneCard>(
                      path: ':grouperId',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // Tolls
        TypedGoRoute<TollFormRoute>(
          path: 'tolls/form/:code',
        ),
        TypedGoRoute<TollProductsRoute>(
          path: 'tolls/products',
          routes: [
            TypedGoRoute<TollProductsByGrouperRoute>(
              path: ':grouperId',
            ),
          ],
        ),
        // Bill payments
        TypedGoRoute<BillPaymentRoute>(
          path: 'billpayment',
          routes: <TypedGoRoute<GoRouteData>>[
            TypedGoRoute<BillPaymentFormRoute>(
              path: 'form',
            ),
          ],
        ),
        TypedGoRoute<GiftCardRoute>(
          path: 'giftcard',
        ),
        TypedGoRoute<SearchByCountryRoute>(
          path: 'search_by_country',
        ),
      ],
    ),
    TypedGoRoute<NotFoundRoute>(path: '/not-found'),
  ],
)
class InititializationShellRoute extends ShellRouteData {
  @override
  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      InitializationPage(
        child: navigator,
      );
}

class NotFoundRoute extends GoRouteData {
  const NotFoundRoute();

  static final GlobalKey<NavigatorState> $navigationKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const NotFoundPage();
}

class HomeRoute extends GoRouteData {
  const HomeRoute();

  static final GlobalKey<NavigatorState> $navigationKey = rootNavigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomePage();
}

// SETTINGS

class SettingsRoute extends GoRouteData {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsPage();
}

// WIRELESS TOPUPS
// BILL PAYMENTS

class BillPaymentRoute extends GoRouteData {
  const BillPaymentRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BillPaymentsPage();
}

class BillPaymentFormRoute extends GoRouteData {
  const BillPaymentFormRoute({
    required this.productName,
    required this.productId,
    this.$extra,
  });

  final String productName;
  final String productId;
  final BillerModel? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      BillPaymentFormPage(
        productId: productId,
        name: productName,
        preloadedBiller: $extra,
      );
}

class GiftCardRoute extends GoRouteData {
  const GiftCardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PrepaidCardsProductsPage(
        ProductCategory.values[ProductCategory.PrepaidOthers.index],
      );
}
