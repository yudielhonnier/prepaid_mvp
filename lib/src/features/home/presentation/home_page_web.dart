import 'package:flutter/material.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/orders_pax_root_page.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/home/presentation/home_page.dart';
import 'package:prepaid/src/features/main_products/presentation/main_products_grid.dart';
import 'package:responsive_builder/responsive_builder.dart';

class HomePageWeb extends ConsumerStatefulWidget {
  const HomePageWeb({super.key});

  @override
  ConsumerState<HomePageWeb> createState() => _HomePageWebState();
}

class _HomePageWebState extends ConsumerState<HomePageWeb> {
  bool _isDrawerOpen = true; // Track drawer state
  bool _end = true;
  @override
  void initState() {
    super.initState();
  }

  void _toggleDrawer() {
    setState(() {
      _isDrawerOpen = !_isDrawerOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final configuration = ref.watch(getConfigurationProvider);

    final showExecutionOnlyMode =
        ref.watch(showExecutionOnlyModeProvider).value ??
            configuration.executionOnlyMode.defaultValue;

    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration:
                const Duration(milliseconds: 250), // Adjust animation duration
            width: getValueForScreenType(
              context: context,
              mobile: false,
              desktop: _isDrawerOpen,
            )
                ? 250.0
                : 65.0, // Set collapsed and expanded widths
            onEnd: () {
              setState(() {
                _end = !_end;
              });
            },
            child: HomeDrawer(
              isExpanded: getValueForScreenType(
                context: context,
                mobile: false,
                desktop: _isDrawerOpen,
              ),
            ), // Replace with your HomeDrawer content
          ),
          Expanded(
            child: Scaffold(
              appBar: AppBar(
                leading: getValueForScreenType(
                  context: context,
                  mobile: null,
                  desktop: IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: _toggleDrawer,
                  ),
                ),
                title: Text(
                  showExecutionOnlyMode ? l10n.orders : l10n.categories,
                  style: theme.textTheme.headlineLarge,
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: TextButton.icon(
                      onPressed: () {
                        ref.read(authControllerProvider.notifier).logout();
                        const LoginRoute().go(context);
                      },
                      icon: const Icon(Icons.logout),
                      label: Text(l10n.logout),
                    ),
                  ),
                ],
              ),
              body: showExecutionOnlyMode
                  ? const OrderPaxRootPage()
                  : SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: 1200,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: MainProductsGrid(
                                  builder: (context, productItems) {
                                    final crossAxisCount =
                                        constraints.maxWidth ~/ 250;
                                    return LayoutGrid(
                                      columnSizes: [
                                        for (var i = 0; i < crossAxisCount; i++)
                                          1.fr,
                                      ],
                                      columnGap: 16,
                                      rowGap: 16,
                                      rowSizes: [
                                        for (var i = 0;
                                            i <
                                                productItems.length /
                                                    crossAxisCount;
                                            i++)
                                          200.px,
                                      ],
                                      children: productItems,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
