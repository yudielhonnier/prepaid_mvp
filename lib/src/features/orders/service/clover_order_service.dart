import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:clover_sdk/clover_sdk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/features/orders/controllers/quick_order_controller.dart';
import 'package:prepaid/src/features/orders/service/order_interface.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clover_order_service.g.dart';

@riverpod
CloverOrder cloverOrder(CloverOrderRef ref) {
  return CloverOrder(ref);
}

class CloverOrder implements OrderInterface {
  CloverOrder(this.ref);

  final Ref ref;
  @override
  Future<void> createOrder(
    PaymentResponseDataModel payentOrder,
  ) async {
    await ref
        .read(
          quickOrderExecuteControllerProvider(
            payentOrder.orderNumber.toString(),
          ).notifier,
        )
        .startPayment(payentOrder.total);
  }

  @override
  Future<void> executeOrder(ExecuteOrderResponseModel results) async {
    final lines = results.ticket!.split('^');
    await CloverSDK.printTextLines(lines);
  }

  @override
  Future<void> processProductOrder(
    CommandResponseModel results,
    ProductTotals totals,
  ) async {
    await ref
        .read(quickOrderExecuteControllerProvider(results.ticket!).notifier)
        .startPayment(totals.total);
  }

  @override
  Future<void> processPendingProductOrder(OrderDetails order) async {}

  @override
  Future<void> printOrder(Map<String, dynamic> order) async {}

  @override
  Future<void> printReceipt(String ticket) async {
    await CloverSDK.printTextLines(
      ticket.split('^'),
    );
  }
}
