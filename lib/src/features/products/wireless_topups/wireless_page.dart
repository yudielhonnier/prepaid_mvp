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

final wirelessSearchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class WirelessShellPage extends ConsumerStatefulWidget {
  const WirelessShellPage({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<WirelessShellPage> createState() => _WirelessShellPageState();
}

class _WirelessShellPageState extends ConsumerState<WirelessShellPage> {
  int getValueFromLocation(BuildContext context) {
    final location = GoRouterState.of(context).fullPath;
    if (location == const WirelessCarriersRoute().location) {
      return 1;
    } else {
      return 0;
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
            ref.read(wirelessSearchProvider.notifier).state = value;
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
              // initialIndex: getValueFromLocation(context),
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
                        Tab(text: 'By Carriers'),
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
                        if (value != 0) {
                          const WirelessProductsRoute().go(context);
                        } else {
                          const WirelessCarriersRoute().go(context);
                        }
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 8,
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

class WirelessCarrierPage extends ConsumerWidget {
  const WirelessCarrierPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(wirelessSearchProvider);

    return Scaffold(
      body: GridCarriersView(
        category: ProductCategory.WirelessNationalRecharge,
        pattern: pattern,
        onCarrierPressed: (carrier) {
          WirelessByCarrierRoute(
            carrierName: carrier.name,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class WirelessProductsByCarrierPage extends ConsumerWidget {
  const WirelessProductsByCarrierPage(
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
        category: ProductCategory.WirelessNationalRecharge,
        carrierName: carrierName,
        onGrouperPressed: (grouper) {
          WirelessByCarrierByGrouperRoute(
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

class WirelessProductsByCarrierByGrouperPage extends ConsumerWidget {
  const WirelessProductsByCarrierByGrouperPage(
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
        category: ProductCategory.WirelessNationalRecharge,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}

class WirelessProductsPage extends ConsumerWidget {
  const WirelessProductsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(wirelessSearchProvider);
    return Scaffold(
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: ProductCategory.WirelessNationalRecharge,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          WirelessByGrouperRoute(
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class WirelessProductsByGrouperPage extends ConsumerWidget {
  const WirelessProductsByGrouperPage(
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
        category: ProductCategory.WirelessNationalRecharge,
        groupId: grouperId,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}
