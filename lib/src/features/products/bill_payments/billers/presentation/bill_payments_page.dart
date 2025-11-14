import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/ssn_text_field.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/alphabetic_scroll_view.dart';
import 'package:prepaid/src/common/widgets/search_input.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/bill_payment_application/application/bill_payment_application_form.dart';
import 'package:prepaid/src/features/bill_payment_application/application/bill_registration_service.dart';
import 'package:prepaid/src/features/products/bill_payments/billers/presentation/utils/icon_for_category.dart';
import 'package:prepaid/src/features/products/bill_payments/billers/services/bill_payments_services.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class BillPaymentsPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider).asData?.value;
    if (auth == null || auth.isUnauthenticated) {
      return const BillPaymentUnauthorized();
    }

    final statusAsync = ref.watch(getBillpaymentMerchantStatusProvider);
    return statusAsync.when(
      data: (data) => switch (data) {
        BillpaymentStatusEnum.None => const BillPaymentNonActive(),
        BillpaymentStatusEnum.Pending => const BillPaymentPending(),
        BillpaymentStatusEnum.Active => const BillersPage(),
      },
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: ServiceErrorWidget(
          error: error.toString(),
          isRefreshing: statusAsync.isRefreshing,
          provider: getBillpaymentMerchantStatusProvider,
        ),
      ),
    );
  }
}

class BillPaymentNonActive extends ConsumerWidget {
  const BillPaymentNonActive({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billPaymentRegistrationStatus =
        ref.watch(billPaymentMerchantRegistrationControllerProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billPayments),
      ),
      extendBodyBehindAppBar: true,
      body: BillPaymentApplicationDataFormBuilder(
        builder: (context, formModel, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.billPaymentNonActiveMainTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.billPaymentNonActiveTitle,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  SSNTextField(
                    formControl: formModel.ssnControl,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  ListTile(
                    titleAlignment: ListTileTitleAlignment.titleHeight,
                    onTap: () {
                      formModel.consentControl.updateValue(
                        !(formModel.consentControl.value ?? false),
                      );
                    },
                    leading: SizedBox.shrink(
                      child: ColoredBox(
                        color: Colors.red,
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ReactiveCheckbox(
                            formControl: formModel.consentControl,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      l10n.billPaymentNonActiveDescription,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  ButtonBar(
                    buttonMinWidth: 500,
                    children: [
                      ReactiveBillPaymentApplicationDataFormConsumer(
                        builder: (context, formModel, child) {
                          if (billPaymentRegistrationStatus.isLoading) {
                            return const FilledButton(
                              onPressed: null,
                              child: SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          return FilledButton(
                            onPressed: formModel.form.valid
                                ? () {
                                    ref
                                        .read(
                                          billPaymentMerchantRegistrationControllerProvider
                                              .notifier,
                                        )
                                        .register(formModel.model.ssn);
                                  }
                                : null,
                            child: Text(l10n.apply),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class BillPaymentUnauthorized extends StatelessWidget {
  const BillPaymentUnauthorized({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billPayments),
      ),
      extendBodyBehindAppBar: true,
      body: BillPaymentApplicationDataFormBuilder(
        builder: (context, formModel, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.billPaymentDemoTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.billPaymentDemoDescription,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  ButtonBar(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          const RegistrationRoute().go(context);
                        },
                        icon: const Icon(
                          Icons.key,
                        ),
                        label: Text(l10n.registerNow),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class BillPaymentPending extends StatelessWidget {
  const BillPaymentPending({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billPayments),
      ),
      extendBodyBehindAppBar: true,
      body: BillPaymentApplicationDataFormBuilder(
        builder: (context, formModel, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.billPaymentPendingTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.billPaymentsPendingDescription,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  ButtonBar(
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          showSupportDialog(context);
                        },
                        icon: const Icon(
                          Icons.help_outline,
                        ),
                        label: Text(l10n.contactSupport),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class BillersPage extends ConsumerStatefulWidget {
  const BillersPage({super.key});

  @override
  ConsumerState<BillersPage> createState() => _BillPaymentsPageState();
}

class _BillPaymentsPageState extends ConsumerState<BillersPage> {
  @override
  Widget build(BuildContext context) {
    const itemExtend = 64.0;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final billersAsync = ref.watch(getBillersProvider);

    final isLoading = billersAsync.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billPayments),
      ),
      endDrawer: Drawer(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.categories,
                  style: theme.textTheme.titleMedium,
                ),
                billersAsync.maybeWhen(
                  orElse: () => const SizedBox.shrink(),
                  data: (billers) {
                    return Consumer(
                      builder: (context, ref, child) {
                        final controllerProvider =
                            billerFilterControllerProvider(billers);
                        final tags = ref.watch(controllerProvider);
                        return Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilterChip(
                              label: Text(l10n.all),
                              selected: tags.all,
                              onSelected: (value) {
                                ref
                                    .read(
                                      controllerProvider.notifier,
                                    )
                                    .setAll();
                              },
                            ),
                            for (final tag in tags.tags.entries)
                              FilterChip(
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // to camel case
                                    Text(
                                      tag.key
                                          .split('_')
                                          .map(
                                            (e) =>
                                                e[0].toUpperCase() +
                                                e.substring(1),
                                          )
                                          .join(' '),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      iconForCategory(tag.key),
                                      size: 16,
                                    ),
                                  ],
                                ),
                                selected: tags.tags[tag.key]!,
                                onSelected: (value) {
                                  ref
                                      .read(
                                        controllerProvider.notifier,
                                      )
                                      .setFilter(tag.key, value);
                                },
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                64,
                0,
                16,
                16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SearchTextInput(
                      isLoading: isLoading,
                      onSumitted: (value) {
                        ref
                            .read(billerSeatchFilterControllerProvider.notifier)
                            .setFilter(value);
                      },
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Builder(
                    builder: (context) {
                      return IconButton.filledTonal(
                        icon: const Icon(
                          Icons.filter_alt,
                        ),
                        onPressed: () {
                          Scaffold.of(context).openEndDrawer();
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final billersAsync = ref.watch(getBillersProvider);

                  return billersAsync.when(
                    error: (error, stack) => ServiceErrorWidget(
                      error: error.toString(),
                      isRefreshing: billersAsync.isRefreshing,
                      provider: getBillersProvider,
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    data: (allBillers) {
                      final billers = ref.watch(
                        getFilteredBillersProvider(billersAsync.value ?? []),
                      );
                      return AlphabetScrollView(
                        key: ValueKey(billers),
                        indexes: billers.map((e) => e.name).toList(),
                        itemCount: billers.length,
                        itemExtend: itemExtend,
                        builder: (context, index) {
                          final biller = billers[index];
                          final theme = Theme.of(context);
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8.0),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              title: Text(
                                biller.name,
                                textAlign: TextAlign.start,
                                style: theme.textTheme.titleMedium,
                              ),
                              subtitle: Row(
                                children: [
                                  ...biller.tag.split('/').map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: theme.colorScheme.surfaceVariant,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            iconForCategory(tag),
                                            size: 12,
                                          ),
                                          const SizedBox(
                                            width: 4,
                                          ),
                                          Text(
                                            tag,
                                            textAlign: TextAlign.start,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme
                                                  .colorScheme.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                              onTap: () {
                                BillPaymentFormRoute(
                                  productId: biller.productId,
                                  productName: biller.name,
                                  $extra: biller,
                                ).go(context);
                              },
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
