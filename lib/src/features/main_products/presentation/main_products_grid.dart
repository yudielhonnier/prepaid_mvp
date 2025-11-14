// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/main_products/application/main_products_service.dart';

class MainProductsGrid extends ConsumerWidget {
  const MainProductsGrid({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Widget> productItems)
      builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mainProductsAsync = ref.watch(mainProductsServiceProvider);

    return mainProductsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) {
        return ServiceErrorWidget(
          error: error.toString(),
          isRefreshing: mainProductsAsync.isRefreshing,
          provider: mainProductsServiceProvider,
        );
      },
      data: (mainProducts) {
        final items = [
          if (mainProducts.data!.contains('wireless'))
            MainProductItem(
              color: Colors.blue[900]!,
              title: l10n.wirelessTopUps,
              icon: Icons.mobile_friendly,
              onPressed: () {
                const WirelessCarriersRoute().go(context);
              },
            ),
          if (mainProducts.data!.contains('international'))
            MainProductItem(
              color: Colors.red,
              title: l10n.internationalTopUps,
              icon: Icons.add_ic_call,
              onPressed: () {
                const InternationalCarriersRoute().go(context);
              },
            ),
          if (mainProducts.data!.contains('sunPass'))
            MainProductItem(
              color: Colors.deepPurple,
              title: l10n.tollReplenishment,
              icon: Icons.minor_crash,
              onPressed: () {
                const TollProductsRoute().go(context);
              },
            ),
          if (mainProducts.data!.contains('international'))
            MainProductItem(
              color: Colors.blue,
              title: l10n.searchByCountry,
              icon: Icons.travel_explore,
              onPressed: () {
                const SearchByCountryRoute().go(context);
              },
            ),
          if (mainProducts.data!.contains('billpayment'))
            MainProductItem(
              color: Colors.green,
              title: l10n.billPayments,
              icon: Icons.receipt_long,
              onPressed: () {
                const BillPaymentRoute().go(context);
              },
            ),
          if (mainProducts.data!.contains('prepaidOthers'))
            MainProductItem(
              color: Colors.orange,
              title: l10n.prepaidCards,
              icon: Icons.credit_card,
              onPressed: () {
                const PrepaidCardsPinlessRoute().go(context);
              },
            ),
          MainProductItem(
            color: Colors.amber,
            title: l10n.giftCards,
            icon: Icons.redeem,
            onPressed: () {
              const GiftCardRoute().go(
                context,
              );
            },
          ),
        ];
        return builder.call(context, items);
      },
    );
  }
}

class MainProductItem extends StatelessWidget {
  const MainProductItem({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final Color color;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color,
        boxShadow: [
          BoxShadow(
            color: Color.alphaBlend(
              color.withAlpha(100),
              theme.colorScheme.shadow,
            ).withAlpha(120),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned(
                      top: 12,
                      left: 12,
                      bottom: 12,
                      child: FittedBox(
                        child: Icon(
                          icon,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 0,
                      child: Icon(
                        icon,
                        color: Colors.white24,
                        size: 120,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                color: Color.alphaBlend(
                  const Color.fromARGB(20, 0, 0, 0),
                  color,
                ),
                child: AutoSizeText(
                  title,
                  maxLines: 1,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
