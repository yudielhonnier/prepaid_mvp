import 'package:auto_size_text/auto_size_text.dart';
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
import 'package:prepaid/src/features/loading/loading_page.dart';
import 'package:prepaid/src/features/main_products/presentation/main_products_grid.dart';
import 'package:prepaid/src/features/registration/presentation/registration_selection_page.dart';
import 'package:responsive_builder/responsive_builder.dart';

class HomePagePax extends ConsumerWidget {
  const HomePagePax({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider).asData?.value;

    final showExecutionOnlyModeAsync = ref.watch(showExecutionOnlyModeProvider);

    return showExecutionOnlyModeAsync.maybeWhen(
      skipLoadingOnReload: true,
      orElse: () => const LoadingPage(),
      data: (showExecutionOnlyMode) {
        return Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                title: AutoSizeText(
                  showExecutionOnlyMode ? l10n.orders : l10n.categories,
                  style: theme.textTheme.displaySmall,
                ),
                actions: [
                  if (auth != null && auth.isUnauthenticated)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: IconButton.filledTonal(
                        onPressed: () {
                          showRegistrationMethodSelection(context);
                        },
                        icon: const Icon(Icons.person_add),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: IconButton.filledTonal(
                      onPressed: () {
                        const SearchRoute().go(context);
                      },
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
              drawer: const HomeDrawer(
                isExpanded: true,
              ),
              body: SafeArea(
                child: showExecutionOnlyMode
                    ? const OrderPaxRootPage()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: LayoutGrid(
                          columnSizes: [1.fr],
                          rowSizes: [
                            getValueForScreenType(
                              context: context,
                              mobile: 450.px,
                              tablet: 4.fr,
                            ),
                            getValueForScreenType(
                              context: context,
                              mobile: 250.px,
                              tablet: 2.fr,
                            ),
                          ],
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: getValueForScreenType(
                                  context: context,
                                  mobile: 16,
                                  tablet: 24,
                                ),
                              ),
                              child: MainProductsGrid(
                                builder: (context, productItems) {
                                  final crossAxisCount = getValueForScreenType(
                                    context: context,
                                    mobile: 2,
                                    tablet: 3,
                                  );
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
                                        1.fr,
                                    ],
                                    children: productItems,
                                  );
                                },
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: TopProductsSection(),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            // Create a backdrop blur effect that covers the whole screen
          ],
        );
      },
    );
  }
}
