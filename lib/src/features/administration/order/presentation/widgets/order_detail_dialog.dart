import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/extensions/commons_extensions.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/dialogs/dialog_methods.dart';
import 'package:prepaid/src/common/widgets/popup/popup_details_widget.dart';
import 'package:prepaid/src/common/widgets/table/row_widget.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/show_binary_dialog.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';

void showOrderDetailDialog({
  required BuildContext context,
  required OrderModel order,
}) {
  showDialog(
    context: context,
    builder: (context) => OrderDetailDialog(
      order: order,
    ),
  );
}

class OrderDetailDialog extends ConsumerWidget {
  const OrderDetailDialog({
    super.key,
    required this.order,
  });
  final OrderModel order;

  void showOptions() {}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refundProvider = refundOrderProvider(order.id!);
    final refund = ref.watch(refundProvider);
    final l10n = context.l10n;
    final provider = getallordersProvider();
    final configuration = ref.watch(getConfigurationProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          l10n.orderDetails,
        ),
        actions: [
          PopupDetailsWidget(
            onRefund: !refund && (order.isRefundable ?? false)
                ? () {
                    showBinaryDialog(
                      context,
                      title: l10n.refund,
                      text: l10n.areYouSureToRefund,
                      actionText: l10n.accept,
                      onAction: () {
                        ref.read(refundProvider.notifier).refund(
                              order.id!,
                              onSuccess: () {
                                ref.invalidate(provider);
                                ToastPrepaid.showSuccess(
                                  context,
                                  message: l10n.refundSuccessfuly,
                                );
                              },
                              onError: () => ToastPrepaid.showFailed(
                                context,
                                message: l10n.refundError,
                              ),
                            );
                      },
                    );
                  }
                : null,
            onSendEmail: configuration.device.sendEmailOrderDetail
                ? () => showSendEmailOrderDialog(context)
                : null,
            //todo:finish this print method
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
                value: order.id?.toString(),
                boldSubtitle: true,
              ),
              RowWidget(
                icon: Icons.point_of_sale,
                title: context.l10n.amount,
                value: '\$${order.amount?.toStringAsFixed(2) ?? ''}',
                boldSubtitle: true,
              ),
              RowWidget(
                icon: Icons.calendar_month,
                title: context.l10n.date,
                value: order.timeStamp?.formattedDateHour(l10n),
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
