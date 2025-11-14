import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/presentation/product_item.dart';
import 'package:readmore/readmore.dart';
import 'package:responsive_builder/responsive_builder.dart';

class ProductForm extends StatelessWidget {
  const ProductForm({
    super.key,
    required this.product,
    required this.form,
  });

  final Product product;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        if (sizingInformation.isTablet || sizingInformation.isDesktop) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: ProductPreview(product: product),
                ),
              ),
              const VerticalDivider(),
              Flexible(
                flex: 3,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: form,
                ),
              ),
            ],
          );
        } else {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(
                  width: 150,
                  child: ProductGridItem(
                    name: product.name,
                    imageName: ImageUtils.getProductImageName(
                      product.code,
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) {
                          return Scaffold(
                            appBar: AppBar(
                              title: Text(product.name),
                            ),
                            body: ProductPreview(product: product),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                form,
              ],
            ),
          );
        }
      },
    );
  }
}

class ProductPreview extends StatelessWidget {
  const ProductPreview({
    super.key,
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: SizedBox(
            width: 200,
            child: ProductGridItem(
              name: product.name,
              imageName: ImageUtils.getProductImageName(
                product.code,
              ),
              onPressed: () {},
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          product.name,
          style: theme.textTheme.titleMedium,
        ),
        if (product.disclaimer != null && product.disclaimer!.isNotEmpty) ...[
          const SizedBox(height: 4),
          ReadMoreText(
            product.disclaimer!,
            trimMode: TrimMode.Line,
            style: theme.textTheme.bodyMedium,
            trimExpandedText: l10n.readLess,
            trimCollapsedText: l10n.readMore,
          ),
        ],
        if (product.instructions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.instructionsForUse,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          ReadMoreText(
            product.instructions.replaceAll('\r\n', ' '),
            trimMode: TrimMode.Line,
            style: theme.textTheme.bodyMedium,
            trimExpandedText: l10n.readLess,
            trimCollapsedText: l10n.readMore,
          ),
        ],
      ],
    );
  }
}
