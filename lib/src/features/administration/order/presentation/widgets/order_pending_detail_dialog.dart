import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/extensions/commons_extensions.dart';
import 'package:prepaid/src/common/widgets/dialogs/dialog_methods.dart';
import 'package:prepaid/src/common/widgets/popup/popup_details_widget.dart';
import 'package:prepaid/src/common/widgets/table/row_widget.dart';

void showOrderPendingDetailDialog({
  required BuildContext context,
  required OrderDetails order,
}) {
  showDialog(
    context: context,
    builder: (context) => OrderPendingDetailDialog(
      order: order,
    ),
  );
}

class OrderPendingDetailDialog extends ConsumerWidget {
  const OrderPendingDetailDialog({
    super.key,
    required this.order,
  });
  final OrderDetails order;

  void showOptions() {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final configuration = ref.watch(getConfigurationProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.orderDetails,
        ),
        actions: [
          PopupDetailsWidget(
            onSendEmail: configuration.device.sendEmailOrderDetail
                ? () => showSendEmailOrderDialog(context)
                : null,
            onPrint: configuration.device.printOrderDetail
                ? () => configuration.services.order.printOrder(order.toJson())
                : null,
          ),
        ],
      ),
      body: SizedBox(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RowWidget(
                title: 'ID:',
                value: order.orderId.toString(),
                boldSubtitle: true,
              ),
              RowWidget(
                icon: Icons.point_of_sale,
                title: context.l10n.amount,
                value: '\$${order.amount.toStringAsFixed(2)}',
                boldSubtitle: true,
              ),
              RowWidget(
                icon: Icons.calendar_month,
                title: context.l10n.date,
                value: order.orderDate.formattedDateHour(l10n),
              ),
              RowWidget(
                title: l10n.productName,
                value: order.productName,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
