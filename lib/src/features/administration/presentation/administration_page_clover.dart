// ignore_for_file: dead_code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/show_binary_dialog.dart';
import 'package:prepaid/src/features/administration/password/administration_password_dialog.dart';
import 'package:prepaid/src/features/administration/password/password_validation_service.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:prepaid/src/features/main_products/presentation/main_products_grid.dart';

class AdministrationPageClover extends ConsumerWidget {
  const AdministrationPageClover({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated =
        ref.watch(passwordValidationServiceProvider).value ?? false;

    final l10n = context.l10n;
    final configuration = ref.watch(getConfigurationProvider);
    final isMerchant =
        ref.watch(authControllerProvider).value?.isMerchant ?? false;
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: configuration
              .device.dontNeedAdministrationFloatingActionButton
          ? null
          : isAuthenticated
              ? FloatingActionButton.extended(
                  onPressed: () {
                    showBinaryDialog(
                      context,
                      title: l10n.atention,
                      text: l10n.areYouSureYouWantToLockAccess,
                      actionText: l10n.accept,
                      onAction: () {
                        ref
                            .read(passwordValidationServiceProvider.notifier)
                            .lock();
                      },
                    );
                  },
                  icon: const Icon(
                    Icons.lock,
                  ),
                  label: Text(l10n.lockAccess),
                )
              : FloatingActionButton.extended(
                  onPressed: () {
                    showAdminstrationPasswordDialog(context);
                  },
                  icon: const Icon(
                    Icons.lock_open,
                  ),
                  label: Text(l10n.unlockAccess),
                ),
      appBar: AppBar(
        title: Text(l10n.administration),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            sliver: SliverGrid(
              delegate: SliverChildListDelegate([
                MainProductItem(
                  color: Colors.blue[900]!,
                  title: l10n.myAccount,
                  icon: Icons.person_2_rounded,
                  onPressed: () {
                    const MerchantProfileRoute().go(context);
                  },
                ),

                MainProductItem(
                  color: Colors.purple,
                  title: l10n.updateNow,
                  icon: Icons.update_rounded,
                  onPressed: () {
                    ref
                        .read(initializationServiceProvider.notifier)
                        .forceUpdate();
                  },
                ),
                if (isAuthenticated &&
                    configuration.device.needAdministrationAuthenticated)
                  MainProductItem(
                    color: Colors.green,
                    title: l10n.salesReport,
                    icon: Icons.auto_graph_rounded,
                    onPressed: () {
                      const SalesReportRoute().go(context);
                    },
                  ),
                if (isAuthenticated)
                  MainProductItem(
                    color: const Color.fromARGB(255, 216, 22, 22),
                    title: l10n.myProducts,
                    icon: Icons.shopping_bag_rounded,
                    onPressed: () {
                      const MerchantCatalogRoute().go(context);
                    },
                  ),
                if (isAuthenticated)
                  if (!configuration.device.needAdministrationAuthenticated &&
                      isMerchant)
                    MainProductItem(
                      color: const Color.fromARGB(255, 3, 221, 3),
                      title: l10n.cashiers,
                      icon: Icons.store,
                      onPressed: () {
                        const CashiersRoute().go(context);
                      },
                    ),
                if (isAuthenticated)
                  if (!configuration.device.needAdministrationAuthenticated &&
                      isMerchant)
                    MainProductItem(
                      color: const Color.fromARGB(255, 216, 90, 90),
                      title: l10n.settings,
                      icon: Icons.settings,
                      onPressed: () {
                        const AdministrationSettingsRoute().go(context);
                      },
                    ),
                //todo: discoment the line below
                // if (isAuthenticated)
                MainProductItem(
                  color: const Color.fromARGB(255, 2, 124, 255),
                  title: l10n.orders,
                  icon: Icons.shopping_cart,
                  onPressed: () {
                    const OrdersRoute().go(context);
                  },
                ),
                MainProductItem(
                  color: const Color.fromARGB(255, 255, 165, 0),
                  title: l10n.pendingOrders,
                  icon: Icons.pending_actions_outlined,
                  onPressed: () {
                    const PendingOrdersRoute().go(context);
                  },
                ),
                // if (isAuthenticated )
                //   MainProductItem(
                //     color: Colors.orange,
                //     title: 'Add or Remove Cashiers',
                //     icon: Icons.badge_outlined,
                //     onPressed: () {},
                //   ),
                // if (isAuthenticated)
                //   MainProductItem(
                //     color: Colors.grey[800]!,
                //     title: 'Settings',
                //     icon: Icons.settings_suggest_rounded,
                //     onPressed: () {},
                //   ),
              ]),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 600,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: 150,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
