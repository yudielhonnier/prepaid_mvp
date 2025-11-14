import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/catalog/application/catalog_service.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/presentation/product_item.dart';

final catalogSearchProvider = StateProvider.autoDispose<String>((ref) {
  return '';
});

class MerchantCatalogPage extends ConsumerWidget {
  const MerchantCatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(getMerchantCatelogProvider);
    final pattern = ref.watch(catalogSearchProvider).toLowerCase();
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text(l10n.myProducts),
          ],
        ),
        bottom: PortraitBottomSearchBar(
          onChanged: (value) {
            ref.read(catalogSearchProvider.notifier).state = value;
          },
        ),
      ),
      body: productsAsync.when(
        data: (allProducts) {
          final products = allProducts
              .where((p) => p.productName.toLowerCase().contains(pattern))
              .toList();
          return ListView.builder(
            itemCount: products.length,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                child: ExpansionTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(168),
                  ),
                  collapsedShape: const RoundedRectangleBorder(),
                  leading: FittedBox(
                    child: SizedBox(
                      width: 100,
                      child: ProductGridItem(
                        imageName: ImageUtils.getProductImageName(
                          product.productCode,
                        ),
                        name: product.productName,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  title: Text(product.productName),
                  subtitle: Text(product.productCode),
                  children: [
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(minWidth: double.infinity),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          horizontalMargin: 64,
                          columns: [
                            DataColumn(label: Text(l10n.denominations)),
                            DataColumn(label: Text(l10n.comission)),
                            DataColumn(label: Text(l10n.revenue)),
                          ],
                          rows: product.denominationCommission.map((e) {
                            final denominations = e.denomination
                                .split('-')
                                .map((e) => e.replaceAll('\$', ''))
                                .map((e) => double.parse(e));
                            final revenue = denominations
                                .map((d) => d * e.commission / 100);
                            final revenueText = revenue
                                .map((e) => '\$${e.toStringAsFixed(2)}')
                                .join(' - ');

                            return DataRow(
                              cells: [
                                DataCell(Text(e.denomination)),
                                DataCell(
                                  Text(
                                    '${e.commission.toStringAsFixed(0)}%',
                                  ),
                                ),
                                DataCell(Text(revenueText)),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => ServiceErrorWidget(
          error: error.toString(),
          isRefreshing: productsAsync.isRefreshing,
          provider: getMerchantCatelogProvider,
        ),
      ),
    );
  }
}

class PortraitBottomSearchBar extends StatelessWidget
    implements PreferredSizeWidget {
  const PortraitBottomSearchBar({
    super.key,
    required this.onChanged,
  });

  final Function(String) onChanged;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return PreferredSize(
      preferredSize: preferredSize,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: SearchTextInput(
          isLoading: false,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
