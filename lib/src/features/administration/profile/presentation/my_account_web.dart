import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';

class MyAccountWeb extends ConsumerWidget {
  const MyAccountWeb({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final newGetSalesSummary = ref.watch(newGetSalesSummaryProvider);
    final size = MediaQuery.of(context).size;
    final titleStyle =
        theme.textTheme.headlineMedium!.copyWith(color: Colors.red);
    final secondRowtitleStyle = theme.textTheme.headlineMedium;
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          width: size.width * 0.8,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.merchantInfo,
                        style: titleStyle,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      auth.when(
                        error: (error, stackTrace) => ServiceErrorWidget(
                          error: error.toString(),
                          isRefreshing: auth.isRefreshing,
                          provider: authControllerProvider,
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        data: (data) {
                          final rowTitleStyle = theme.textTheme.bodyLarge!
                              .copyWith(fontWeight: FontWeight.bold);
                          return Column(
                            children: [
                              MyRowTextWidget(
                                title: 'MID',
                                styleTitle: rowTitleStyle,
                                subtitle: data.merchantId.toString(),
                              ),
                              MyRowTextWidget(
                                title: l10n.cashier,
                                styleTitle: rowTitleStyle,
                                subtitle: '',
                              ),
                              MyRowTextWidget(
                                title: l10n.customerService,
                                styleTitle: rowTitleStyle,
                                subtitle: '',
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.sales,
                        style: titleStyle,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      newGetSalesSummary.when(
                        error: (error, stackTrace) => ServiceErrorWidget(
                          error: error.toString(),
                          isRefreshing: auth.isRefreshing,
                          provider: authControllerProvider,
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        data: (data) {
                          return MyRowTextWidget(
                            title: l10n.todaySSales,
                            styleTitle: theme.textTheme.headlineMedium,
                            subtitle: '\$${data.todaySales.toStringAsFixed(2)}',
                          );
                        },
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Text(
                        l10n.creditsLimit,
                        style: titleStyle,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      newGetSalesSummary.when(
                        error: (error, stackTrace) => ServiceErrorWidget(
                          error: error.toString(),
                          isRefreshing: auth.isRefreshing,
                          provider: authControllerProvider,
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        data: (data) {
                          return Column(
                            children: [
                              MyRowTextWidget(
                                title: l10n.creditLimit,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.creditLimit.toStringAsFixed(2)}',
                              ),
                              MyRowTextWidget(
                                title: l10n.dailyCreditLimit,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.dailyLimit.toStringAsFixed(2)}',
                              ),
                              MyRowTextWidget(
                                title: l10n.currentBalance,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.currentBalance.toStringAsFixed(2)}',
                              ),
                              MyRowTextWidget(
                                title: l10n.available,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.available.toStringAsFixed(2)}',
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyRowTextWidget extends StatelessWidget {
  const MyRowTextWidget({
    super.key,
    required this.title,
    this.styleTitle,
    required this.subtitle,
    this.styleSubtitle,
  });
  final String title;
  final TextStyle? styleTitle;
  final String subtitle;
  final TextStyle? styleSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          '$title:',
          style: styleTitle,
        ),
        const SizedBox(width: 4), // Espacio entre los textos
        Expanded(
          child: Text(
            subtitle,
            style: styleSubtitle,
          ),
        ),
      ],
    );
  }
}
