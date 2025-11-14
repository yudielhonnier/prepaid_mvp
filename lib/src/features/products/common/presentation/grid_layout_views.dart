// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/models/carrier.dart';
import 'package:prepaid/src/common/models/grouper.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/theming/constants.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/application/carrier_services.dart';
import 'package:prepaid/src/features/products/common/application/grouper_services.dart';
import 'package:prepaid/src/features/products/common/application/product_services.dart';
import 'package:prepaid/src/features/products/common/presentation/product_item.dart';

class GridCarriersView extends ConsumerWidget {
  const GridCarriersView({
    this.pattern,
    this.category,
    required this.onCarrierPressed,
  });

  final String? pattern;
  final ProductCategory? category;

  final Function(Carrier carrier)? onCarrierPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final carriersAsync = ref.watch(
      getCarriersByProvider(
        pattern: pattern,
        category: category,
      ),
    );
    return carriersAsync.when(
      error: (error, stackTrace) => Center(
        child: Text(
          '$error\n$stackTrace',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      data: (carriers) {
        carriers.sort(
          (a, b) => a.name.compareTo(b.name),
        );
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: kImageAspectRatio,
          ),
          itemCount: carriers.length,
          itemBuilder: (context, index) {
            final carrier = carriers[index];
            return ProductGridItem(
              name: carrier.name,
              debugLabel: carrier.name,
              imageName: ImageUtils.getCarrierImageName(carrier.name),
              onPressed: () {
                onCarrierPressed?.call(carrier);
              },
            );
          },
        );
      },
    );
  }
}

class GridProductAndGroupersView extends ConsumerWidget {
  const GridProductAndGroupersView({
    required this.category,
    this.pattern,
    this.groupId,
    this.carrierName,
    this.countryCode,
    this.countryCode3,
    required this.onProductPressed,
    required this.onGrouperPressed,
  });

  final ProductCategory category;
  final String? pattern;
  final int? groupId;
  final String? carrierName;
  final String? countryCode;
  final String? countryCode3;

  final Function(Product product)? onProductPressed;
  final Function(Grouper grouper)? onGrouperPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final productsAsync = ref.watch(
      getProductsByProvider(
        category: category,
        groupId: groupId,
        countryCode: countryCode,
        countryCode3: countryCode3,
        carrierName: carrierName,
        pattern: pattern,
      ),
    );

    final groupersAsync = ref.watch(
      getProductGroupersByProvider(
        pattern: '',
      ),
    );

    final results = combineAsyncData(productsAsync, groupersAsync);

    return results.when(
      data: (data) {
        final products = data.$1;
        final groupers = data.$2;

        final productsWithoutGrouper = products.where((p) => p.grouperId == 0);

        final productsWithGrouper = products.where((p) => p.grouperId != 0);

        final activeGrouperIds =
            productsWithGrouper.map((p) => p.grouperId).toSet();

        final activeGroupers =
            groupers.where((g) => activeGrouperIds.contains(g.grouperId));

        final productWidgets = productsWithoutGrouper.map(
          (product) {
            return (
              name: product.name,
              widget: ProductGridItem(
                name: product.name,
                debugLabel: product.code,
                imageName: ImageUtils.getProductImageName(product.code),
                onPressed: () {
                  onProductPressed?.call(product);
                },
              )
            );
          },
        ).toList();

        final grouperWidgets = activeGroupers.map(
          (grouper) {
            return (
              name: grouper.name,
              widget: ProductGridItem(
                name: grouper.name,
                debugLabel: grouper.grouperId.toString(),
                imageName: ImageUtils.getGrouperImageName(grouper.grouperId),
                onPressed: () {
                  onGrouperPressed?.call(grouper);
                },
              )
            );
          },
        ).toList();

        final itemsSortedByName = [
          ...productWidgets,
          ...grouperWidgets,
        ]..sort((a, b) => a.name.compareTo(b.name));

        final items = itemsSortedByName.map((e) => e.widget).toList();

        if (items.isEmpty) {
          return Center(
            child: Text(l10n.noProductsFound),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: kImageAspectRatio,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return items[index];
          },
        );
      },
      error: (error, stackTrace) => Center(
        child: Text(
          '$error',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class GridProductsView extends ConsumerWidget {
  const GridProductsView({
    required this.onProductPressed,
    this.category,
    this.pattern,
    this.groupId,
    this.carrierName,
    this.countryCode3,
  });

  final ProductCategory? category;
  final String? pattern;
  final int? groupId;
  final String? carrierName;
  final String? countryCode3;

  final Function(Product product)? onProductPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(
      getProductsByProvider(
        groupId: groupId,
        countryCode3: countryCode3,
        carrierName: carrierName,
        category: category,
        pattern: pattern,
      ),
    );

    return productsAsync.when(
      error: (error, stackTrace) => Center(
        child: Text(
          '$error\n$stackTrace',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      data: (products) {
        products.sort(
          (a, b) => a.name.compareTo(b.name),
        );
        return SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: kImageAspectRatio,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductGridItem(
                name: product.name,
                debugLabel: product.code,
                imageName: ImageUtils.getProductImageName(product.code),
                onPressed: () {
                  onProductPressed?.call(product);
                },
              );
            },
          ),
        );
      },
    );
  }
}

AsyncValue<(A, B)> combineAsyncData<A, B>(
  AsyncValue<A> a,
  AsyncValue<B> b,
) {
  final record = (a: a, b: b);
  return switch (record) {
    // Any of them is an error
    (a: AsyncError _, b: _) ||
    (a: _, b: AsyncError _) =>
      AsyncValue<(A a, B b)>.error(
        '${record.a.asError?.error ?? record.b.asError?.error}',
        record.a.asError?.stackTrace ?? record.b.asError!.stackTrace,
      ),
    // Both are async values
    (a: AsyncData _, b: AsyncData _) => AsyncValue.data(
        (record.a.asData!.value, record.b.asData!.value),
      ),
    // Otherwise, show a loading indicator
    (a: _, b: _) => const AsyncValue.loading(),
  };
}
