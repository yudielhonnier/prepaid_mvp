import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/pdf/order_pdf_service.dart';
import 'package:prepaid/src/features/orders/controllers/quick_order_controller.dart';
import 'package:prepaid/src/features/orders/service/order_interface.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'web_order_service.g.dart';

@riverpod
WebOrder webOrder(WebOrderRef ref) {
  return WebOrder(ref);
}

class WebOrder implements OrderInterface {
  WebOrder(this.ref);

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
        .showExecuteOrder();
  }

  @override
  Future<void> executeOrder(ExecuteOrderResponseModel results) async {}

  @override
  Future<void> processProductOrder(
    CommandResponseModel results,
    ProductTotals _,
  ) async {
    await ref
        .read(quickOrderExecuteControllerProvider(results.ticket!).notifier)
        .showExecuteOrder();
  }

  @override
  Future<void> processPendingProductOrder(OrderDetails order) async {}

  @override
  Future<void> printOrder(Map<String, dynamic> order) async {
    await OrderPDFService.printOrder(order);
  }

  @override
  Future<void> printReceipt(String receipt) async {
    await OrderPDFService.printReceipt(receipt);
  }
}
