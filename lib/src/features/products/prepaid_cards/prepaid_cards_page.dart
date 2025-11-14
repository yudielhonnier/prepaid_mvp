// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/features/products/common/presentation/grid_layout_views.dart';
import 'package:prepaid/src/features/products/common/presentation/topbar_search.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';

final prepaidCardsSearchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class PrepaidCardsShellPage extends ConsumerStatefulWidget {
  const PrepaidCardsShellPage({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PrepaidCardsShellPage> createState() =>
      _PrepaidCardsShellPageState();
}

class _PrepaidCardsShellPageState extends ConsumerState<PrepaidCardsShellPage> {
  int getValueFromLocation(BuildContext context) {
    final location = GoRouterState.of(context).fullPath;
    if (location == const PrepaidCardsPinlessRoute().location) {
      return 0;
    } else {
      return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searchField = searchBuilder(
      context,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SearchTextInput(
          isLoading: false,
          onChanged: (value) {
            ref.read(prepaidCardsSearchProvider.notifier).state = value;
          },
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Builder(
          builder: (context) {
            return DefaultTabController(
              length: 2,

              initialIndex: getValueFromLocation(context),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color:
                          Theme.of(context).colorScheme.outline.withAlpha(50),
                    ),
                    child: TabBar(
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        Tab(text: l10n.pinlessCards),
                        Tab(text: l10n.phoneCards),
                      ],
                      splashBorderRadius: BorderRadius.circular(100),
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      isScrollable: true,
                      labelColor: Theme.of(context).colorScheme.onSecondary,
                      unselectedLabelColor:
                          Theme.of(context).colorScheme.onBackground,
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      onTap: (value) {
                        if (value == 0) {
                          const PrepaidCardsPinlessRoute().go(
                            context,
                          );
                        } else {
                          const PrepaidCardsPhoneCardRoute().go(
                            context,
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 16,
                  ),
                  if (searchField.onDesktop != null)
                    Flexible(
                      child: searchField.onDesktop!,
                    ),
                ],
              ),

              // child: Container(
              //   decoration: BoxDecoration(
              //     borderRadius: BorderRadius.circular(100),
              //     color: Theme.of(context).colorScheme.outline.withAlpha(50),
              //   ),
              //   child: TabBar(
              //     tabs: [
              //       Tab(text: l10n.pinlessCards),
              //       Tab(text: l10n.phoneCards),
              //     ],
              //     padding: const EdgeInsets.all(0.0),
              //     splashBorderRadius: BorderRadius.circular(100),
              //     dividerColor: Colors.transparent,
              //     indicatorSize: TabBarIndicatorSize.tab,
              //     isScrollable: true,
              //     labelColor: Theme.of(context).colorScheme.onSecondary,
              //     unselectedLabelColor:
              //         Theme.of(context).colorScheme.onBackground,
              //     indicator: BoxDecoration(
              //       borderRadius: BorderRadius.circular(100),
              //       color: Theme.of(context).colorScheme.secondary,
              //     ),
              //     onTap: (value) {
              //       if (value == 0) {
              //         const PrepaidCardsPinlessRoute().go(
              //           context,
              //         );
              //       } else {
              //         const PrepaidCardsPhoneCardRoute().go(
              //           context,
              //         );
              //       }
              //     },
              //   ),
              // ),
            );
          },
        ),
        bottom: searchField.onMobile,
      ),
      body: widget.child,
    );
  }
}

class PrepaidCardsProductsPage extends ConsumerWidget {
  const PrepaidCardsProductsPage(
    this.category,
  );

  final ProductCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(prepaidCardsSearchProvider);
    return Scaffold(
      appBar: AppBar(
        title: SearchTextInput(
          isLoading: false,
          onChanged: (value) {
            ref.read(prepaidCardsSearchProvider.notifier).state = value;
          },
        ),
      ),
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: category,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          PrepaidCardProductsByGrouperRouteByPinless(
            category: category.index,
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class PrepaidCardsPhoneCardPage extends ConsumerWidget {
  const PrepaidCardsPhoneCardPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(prepaidCardsSearchProvider);
    return Scaffold(
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: ProductCategory.PrepaidPhoneCard,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          PrepaidCardProductsByGrouperRouteByPhoneCard(
            category: ProductCategory.PrepaidPhoneCard.index,
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class PrepaidCardsPinlessPage extends ConsumerWidget {
  const PrepaidCardsPinlessPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(prepaidCardsSearchProvider);
    return Scaffold(
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: ProductCategory.PrepaidPinless,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          PrepaidCardProductsByGrouperRouteByPinless(
            category: ProductCategory.PrepaidPinless.index,
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class PrepaidCardsProductsByGrouperPage extends ConsumerWidget {
  const PrepaidCardsProductsByGrouperPage(
    this.grouperId,
    this.category,
  );

  final int grouperId;
  final ProductCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(prepaidCardsSearchProvider);
    return Scaffold(
      appBar: AppBar(),
      body: GridProductsView(
        pattern: pattern,
        category: category,
        groupId: grouperId,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}
