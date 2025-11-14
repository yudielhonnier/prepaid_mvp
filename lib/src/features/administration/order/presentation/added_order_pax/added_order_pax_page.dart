import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/extensions/commons_extensions.dart';
import 'package:prepaid/src/common/widgets/infinite_scroll/paged_list_view_widget.dart';
import 'package:prepaid/src/common/widgets/status/provider_status.dart';
import 'package:prepaid/src/common/widgets/table/element_widget.dart';
import 'package:prepaid/src/common/widgets/table/list_view_widget.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/widgets/order_pending_detail_dialog.dart';
import 'package:prepaid/src/features/orders/controllers/product_order_controller.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/payment_confirm_dialog.dart';

class AddedOrderPaxPage extends ConsumerStatefulWidget {
  const AddedOrderPaxPage({super.key});

  @override
  ConsumerState<AddedOrderPaxPage> createState() => _AddedOrderPaxPageState();
}

class _AddedOrderPaxPageState extends ConsumerState<AddedOrderPaxPage>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return ProviderStatus(
      provider: getAllOrdersPendingProvider(),
      header: (_) => const SizedBox(),
      data: (data) => ListViewWidget(
        itemCount: data.length,
        itemBuilder: (_, index) {
          final order = data[index];
          return Stack(
            children: [
              ElementWidget(
                title:
                    'Order #: ${order.orderId}${" - \$${order.amount.toStringAsFixed(2)}"}',
                subtitle1: order.orderDate.formattedDateHour(l10n),
                details: () {
                  showOrderPendingDetailDialog(
                    context: context,
                    order: order,
                  );
                },
              ),
              Positioned(
                right: 40,
                top: 5,
                child: _buildExecuteButton(
                  context,
                  l10n,
                  ref,
                  order,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  IconButton _buildExecuteButton(
    BuildContext context,
    AppLocalizations l10n,
    WidgetRef ref,
    OrderDetails e,
  ) {
    // final executeProvider = executeOrderProvider(e.orderId);

    return IconButton.filled(
      onPressed: () async {
        final totals = ProductTotals(
          amount: e.amount,
          tax: e.tax,
          fee: e.fee,
        );

        showPaymentConfirmDialog(
          context,
          productName: e.productName,
          amount: totals.total,
          onConfirm: () async {
            await ref
                .read(productOrderControllerProvider.notifier)
                .processPendingProductOrder(e);
            ref.invalidate(getAllOrdersPendingProvider);
          },
        );
      },
      icon: const Icon(Icons.add_task_outlined),
      color: Colors.amber,
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}
