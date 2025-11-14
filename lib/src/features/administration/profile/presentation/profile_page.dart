// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/responsive_flex_builder.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/invoices/application/invoice_service.dart';
import 'package:prepaid/src/features/administration/password/password_validation_service.dart';
import 'package:prepaid/src/features/administration/profile/application/account_service.dart';
import 'package:prepaid/src/features/administration/profile/application/billing_service.dart';
import 'package:prepaid/src/features/products/common/products.dart';

class MerchantProfilePage extends ConsumerWidget {
  const MerchantProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const MerchantProfilePageClover();
    // final configuration = ref.watch(getConfigurationProvider);
    // switch (device) {
    //   case Device.Clover:
    //     return const MerchantProfilePageClover();
    //   case Device.Web:
    //     return const MyAccountWeb();
    // }
  }
}

class MerchantProfilePageClover extends ConsumerWidget {
  const MerchantProfilePageClover({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(passwordValidationServiceProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ResponsiveFlexBuilder(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ProfileInfoView(),
                if (isAdmin) const BillingTotalsView(),
              ],
            ),
            if (isAdmin) const BillingInfoView(),
          ],
          verticalBuilder: (context, children) => children,
          horizontalBuilder: (context, children) => [
            Expanded(child: children[0]),
            if (isAdmin) Expanded(child: children[1]),
          ],
        ),
      ),
    );
  }
}

class ValueTitle extends StatelessWidget {
  const ValueTitle({
    super.key,
    required this.name,
    required this.value,
  });

  final String name;
  final Object value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$name: ',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            TextSpan(
              text: value.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInfoView extends ConsumerWidget {
  const ProfileInfoView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountDataAsync = ref.watch(getAccountDataProvider);
    final l10n = context.l10n;
    final configuration = ref.watch(getConfigurationProvider);

    final theme = Theme.of(context);
    return accountDataAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: accountDataAsync.isRefreshing,
        provider: getAccountDataProvider,
      ),
      data: (profile) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.general,
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ValueTitle(
                        name: l10n.merchantId,
                        value: profile.auth.merchantId,
                      ),
                      if (!configuration.device.hasTerminalId)
                        ValueTitle(
                          name: l10n.terminalId,
                          value: profile.auth.terminalId,
                        ),
                      if (!configuration.device.hasSerialNumber)
                        ValueTitle(
                          name: l10n.serialNumber,
                          value: profile.auth.serialNumber,
                        ),
                      ValueTitle(
                        name: l10n.tax,
                        value: profile.merchant.tax,
                      ),
                      ValueTitle(
                        name: l10n.updatedOn,
                        value: DateFormat('dd/MM/yyyy, hh:mm:ss')
                            .format(profile.lastUpdate),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class BillingInfoView extends ConsumerWidget {
  const BillingInfoView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billingInfoAsync = ref.watch(getMerchantBillingInfoProvider);

    final theme = Theme.of(context);
    final l10n = context.l10n;
    return billingInfoAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: billingInfoAsync.isRefreshing,
        provider: getAccountDataProvider,
      ),
      data: (billing) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32.0, 32.0, 32.0, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.billingPrepaid,
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ValueTitle(
                        name: l10n.accountStatus,
                        value: billing.status.name,
                      ),
                      ValueTitle(
                        name: l10n.creditLimit,
                        value: '\$${billing.creditLimit.toStringAsFixed(2)}',
                      ),
                      ValueTitle(
                        name: l10n.dailyLimit,
                        value: '\$${billing.dailyLimit.toStringAsFixed(2)}',
                      ),
                      ValueTitle(
                        name: l10n.available,
                        value: '\$${billing.available.toStringAsFixed(2)}',
                      ),
                      ValueTitle(
                        name: l10n.currentBalance,
                        value: '\$${billing.currentBalance.toStringAsFixed(2)}',
                      ),
                      ValueTitle(
                        name: l10n.todaySales,
                        value: '\$${billing.todaySales.toStringAsFixed(2)}',
                      ),
                      ValueTitle(
                        name: l10n.dueDate,
                        value: DateFormat.MMMEd().format(billing.dueDate),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Text(
                    billing.achMessage,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class BillingTotalsView extends ConsumerStatefulWidget {
  const BillingTotalsView({super.key});

  @override
  ConsumerState<BillingTotalsView> createState() => _BillingTotalsViewState();
}

class _BillingTotalsViewState extends ConsumerState<BillingTotalsView> {
  late GetMerchantInvoicesProvider last7daysProvider;
  @override
  void initState() {
    last7daysProvider = GetMerchantInvoicesProvider(
      startDate: DateTime.now().subtract(7.days),
      endDate: DateTime.now(),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final billingInfoAsync = ref.watch(getMerchantBillingInfoProvider);
    final last7DaysInvoicesAsync = ref.watch(
      last7daysProvider,
    );
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return billingInfoAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: billingInfoAsync.isRefreshing,
        provider: getAccountDataProvider,
      ),
      data: (billing) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(32.0, 32.0, 32.0, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.sales,
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.last7Days,
                        style: theme.textTheme.titleMedium,
                      ),
                      last7DaysInvoicesAsync.maybeWhen(
                        orElse: () => const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(),
                        ),
                        data: (data) {
                          if (data.invoicesField.isEmpty) {
                            return CheckoutTotals(
                              entries: [
                                ValueEntry(
                                  l10n.sales,
                                  0,
                                ),
                                ValueEntry(
                                  l10n.earned,
                                  0,
                                  style: theme.textTheme.labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            );
                          }
                          return CheckoutTotals(
                            entries: [
                              ValueEntry(
                                l10n.sales,
                                data.invoicesField
                                    .map((e) => e.subtotalAmountField)
                                    .reduce(
                                      (value, element) => element + value,
                                    ),
                              ),
                              ValueEntry(
                                l10n.earned,
                                data.invoicesField
                                    .map((e) => e.discountAmountField)
                                    .reduce(
                                      (value, element) => element + value,
                                    ),
                                style: theme.textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Text(
                    l10n.profileSalesMessage,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      const InvoicesRoute().go(context);
                    },
                    icon: const Icon(Icons.receipt),
                    label: Text(l10n.otherInvoices),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
