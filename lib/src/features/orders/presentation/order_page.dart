// ignore_for_file: public_member_api_docs, sort_constructors_first
// ignore_for_file: dead_code

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/widgets/send_sms_email.dart';
import 'package:prepaid/src/features/orders/controllers/quick_order_controller.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';

class OrderPage extends ConsumerWidget {
  const OrderPage({super.key, required this.ticket});

  final String ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quickOrderExecuteControllerProvider(ticket);
    final orderState = ref.watch(provider);
    final configuration = ref.watch(getConfigurationProvider);
    final l10n = context.l10n;

    return Scaffold(
      body: Center(
        child: switch (orderState) {
          final OrderIdle _ => OrderLoadingWidget(
              title: l10n.orderIdleStateTitle,
              subtitle: l10n.pleaseWaitAMomentDoNotCloseTheApp,
            ),
          final OrderToPay state => OrderLoadingWidget(
              title: l10n.orderAddedStateTitle,
              subtitle: l10n.pleaseWaitAMomentDoNotCloseTheApp,
              actions: [
                FilledButton(
                  child: Text(l10n.confirmOrder),
                  onPressed: () {
                    ref.read(provider.notifier).payOrder(state.amount);
                  },
                ),
              ],
            ),
          final OrderPaying _ => OrderLoadingWidget(
              title: l10n.orderPayingTitle,
              isLoading: true,
            ),
          final OrderPayError state => OrderLoadingWidget(
              title: l10n.orderPayErrorStateTitle,
              subtitle: l10n.orderPayErrorStateDescription,
              actions: [
                FilledButton.tonal(
                  child: Text(l10n.cancel),
                  onPressed: () {
                    context.pop();
                  },
                ),
                FilledButton(
                  child: Text(l10n.tryAgain),
                  onPressed: () {
                    ref.read(provider.notifier).payOrder(state.amount);
                  },
                ),
              ],
            ),
          final OrderPaid _ => OrderLoadingWidget(
              title: l10n.orderPaidStateTitle,
              subtitle: l10n.pleaseWaitAMomentDoNotCloseTheApp,
              isLoading: true,
              actions: [
                FilledButton.tonal(
                  child: Text(l10n.executeOrderNow),
                  onPressed: () {
                    ref.read(provider.notifier).executeOrder();
                  },
                ),
              ],
            ),
          final OrderExecuting _ => OrderLoadingWidget(
              title: l10n.orderExecutingStateTitle,
              subtitle: l10n.pleaseWaitAMomentDoNotCloseTheApp,
              isLoading: true,
            ),
          final OrderExecuteError state => OrderLoadingWidget(
              title: state.error,
              subtitle: l10n.orderExecuteErrorDescription,
              actions: [
                TextButton(
                  child: Text(l10n.contactSupport),
                  onPressed: () {
                    showSupportDialog(context);
                  },
                ),
                FilledButton(
                  child: Text(l10n.goBack),
                  onPressed: () {
                    context.pop();
                  },
                ),
                FilledButton.tonal(
                  child: Text(l10n.goHome),
                  onPressed: () {
                    const HomeRoute().go(context);
                  },
                ),
              ],
            ),
          final OrderExecuted state => OrderLoadingWidget(
              title: l10n.orderExecutedStateDescription,
              subtitle: l10n.orderExecutedSubtitle,
              width: 600,
              extraWidget: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 300,
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          state.receipt.splitMapJoin(
                            '^',
                            onMatch: (p0) => '\n',
                          ),
                        ),
                      ),
                    ),
                  ),
                  _buildButtonList(l10n, state, configuration, context),
                ],
              ),
              actions: [
                FilledButton(
                  child: Text(l10n.goHome),
                  onPressed: () {
                    const HomeRoute().go(context);
                  },
                ),
              ],
            ),
        },
      ),
    );
  }

  Widget _buildButtonList(
    AppLocalizations l10n,
    OrderExecuted state,
    Configuration configuration,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          //PRINT
          FilledButton.tonalIcon(
            icon: const Icon(Icons.print),
            label: Text(
              l10n.printReceipt,
            ),
            onPressed: () async {
              await configuration.services.order.printReceipt(state.receipt);
            },
          ),
          const SizedBox(
            width: 8,
          ),
          // EMAIL
          if (configuration.device.sendEmailAndSms)
            FilledButton.tonalIcon(
              icon: const Icon(Icons.email),
              label: Text(
                l10n.email,
              ),
              onPressed: () async {
                await showSendEmailDialog(
                  context,
                  orderId: state.orderId,
                  order: state.order,
                );
              },
            ),
          const SizedBox(
            width: 8,
          ),
          // SMS
          FilledButton.tonalIcon(
            icon: const Icon(Icons.sms),
            label: Text(
              l10n.sms,
            ),
            onPressed: () async {
              await showSendSMSAndTermsDialog(
                context,
                orderId: state.orderId,
                order: state.order,
              );
            },
          ),
        ],
      ),
    );
  }
}

class OrderLoadingWidget extends StatelessWidget {
  const OrderLoadingWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.extraWidget,
    this.isLoading = false,
    this.width = 400,
  });

  final String title;
  final String? subtitle;
  final Widget? extraWidget;
  final bool isLoading;
  final List<Widget> actions;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium,
              ),
              if (subtitle != null) Text(subtitle!),
              if (extraWidget != null) extraWidget!,
              if (isLoading) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
              if (actions.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.center,
                  children: actions,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
