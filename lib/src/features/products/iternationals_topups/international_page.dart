// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/features/products/common/application/grouper_services.dart';
import 'package:prepaid/src/features/products/common/presentation/grid_layout_views.dart';
import 'package:prepaid/src/features/products/common/presentation/topbar_search.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';

final internationalSearchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class InternationalShellPage extends ConsumerStatefulWidget {
  const InternationalShellPage({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<InternationalShellPage> createState() =>
      _InternationalShellPageState();
}

class _InternationalShellPageState
    extends ConsumerState<InternationalShellPage> {
  int getValueFromLocation(BuildContext context) {
    final location = GoRouterState.of(context).fullPath;
    if (location == const InternationalCarriersRoute().location) {
      return 0;
    } else {
      return 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchField = searchBuilder(
      context,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: SearchTextInput(
          isLoading: false,
          onChanged: (value) {
            ref.read(internationalSearchProvider.notifier).state = value;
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
                      tabs: const [
                        Tab(text: 'Carriers'),
                        Tab(text: 'Products'),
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
                        if (value == 1) {
                          const InternationalProductsRoute().go(context);
                        } else {
                          const InternationalCarriersRoute().go(context);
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
            );
          },
        ),
        bottom: searchField.onMobile,
      ),
      body: widget.child,
    );
  }
}

class InternationalCarrierPage extends ConsumerWidget {
  const InternationalCarrierPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(internationalSearchProvider);

    return Scaffold(
      body: GridCarriersView(
        category: ProductCategory.WirelessInternationalRecharge,
        pattern: pattern,
        onCarrierPressed: (carrier) {
          InternationalByCarrierRoute(
            carrierName: carrier.name,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class InternationalProductsByCarrierPage extends ConsumerWidget {
  const InternationalProductsByCarrierPage(
    this.carrierName,
  );

  final String carrierName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(carrierName),
      ),
      body: GridProductAndGroupersView(
        category: ProductCategory.WirelessInternationalRecharge,
        carrierName: carrierName,
        onGrouperPressed: (grouper) {
          InternationalByCarrierByGrouperRoute(
            carrierName: carrierName,
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}

class InternationalProductsByCarrierByGrouperPage extends ConsumerWidget {
  const InternationalProductsByCarrierByGrouperPage(
    this.carrierName,
    this.grouperId,
  );

  final String carrierName;
  final int grouperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grouper = ref
        .watch(
          getProductGrouperProvider(
            groupId: grouperId,
          ),
        )
        .value;
    return Scaffold(
      appBar: AppBar(
        title: Text(grouper?.name ?? ''),
      ),
      body: GridProductsView(
        carrierName: carrierName,
        groupId: grouperId,
        category: ProductCategory.WirelessInternationalRecharge,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}

class InternationalProductsPage extends ConsumerWidget {
  const InternationalProductsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(internationalSearchProvider);
    return Scaffold(
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: ProductCategory.WirelessInternationalRecharge,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          InternationalByGrouperRoute(
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class InternationalProductsByGrouperPage extends ConsumerWidget {
  const InternationalProductsByGrouperPage(
    this.grouperId,
  );

  final int grouperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final grouper = ref
        .watch(
          getProductGrouperProvider(
            groupId: grouperId,
          ),
        )
        .value;
    return Scaffold(
      appBar: AppBar(
        title: Text(grouper?.name ?? ''),
      ),
      body: GridProductsView(
        category: ProductCategory.WirelessInternationalRecharge,
        groupId: grouperId,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}
