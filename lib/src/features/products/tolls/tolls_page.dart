// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/features/products/common/presentation/grid_layout_views.dart';
import 'package:prepaid/src/features/products/common/utils/product_universal_action.dart';

final tollSearchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class TollProductsPage extends ConsumerWidget {
  const TollProductsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pattern = ref.watch(tollSearchProvider);
    return Scaffold(
      appBar: AppBar(
        title: SearchTextInput(
          isLoading: false,
          onChanged: (value) {
            ref.read(tollSearchProvider.notifier).state = value;
          },
        ),
      ),
      body: GridProductAndGroupersView(
        pattern: pattern,
        category: ProductCategory.BillPaymentToll,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
        onGrouperPressed: (grouper) {
          TollProductsByGrouperRoute(
            grouperId: grouper.grouperId,
          ).go(
            context,
          );
        },
      ),
    );
  }
}

class TollProductsByGrouperPage extends ConsumerWidget {
  const TollProductsByGrouperPage(
    this.grouperId,
  );

  final int grouperId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(),
      body: GridProductsView(
        category: ProductCategory.BillPaymentToll,
        groupId: grouperId,
        onProductPressed: (product) {
          product.goToFormPage(context);
        },
      ),
    );
  }
}
