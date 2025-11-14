import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/cashier_page.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_page_web.dart';
import 'package:prepaid/src/features/settings/presentation/settings_page_web.dart';

class AdministrationPageWeb extends ConsumerWidget {
  const AdministrationPageWeb({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.cashiers),
              Tab(text: l10n.settings),
              Tab(text: l10n.orders),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            CashierPage(),
            SettingsPageWeb(),
            OrdersPageWeb(),
          ],
        ),
      ),
    );
  }
}
