import 'dart:developer';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/features/orders/controllers/quick_order_controller.dart';
import 'package:prepaid/src/features/orders/service/order_interface.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pax_order_service.g.dart';

@riverpod
PaxOrder paxOrder(PaxOrderRef ref) {
  return PaxOrder(ref);
}

class PaxOrder implements OrderInterface {
  PaxOrder(this.ref);

  final Ref ref;
  @override
  Future<void> createOrder(
    PaymentResponseDataModel payentOrder,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<void> executeOrder(ExecuteOrderResponseModel results) async {}

  @override
  Future<void> processProductOrder(
    CommandResponseModel results,
    ProductTotals _,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<void> processPendingProductOrder(OrderDetails order) async {
    await ref
        .read(quickOrderExecuteControllerProvider('${order.orderId}').notifier)
        .showExecuteOrder();
  }

  @override
  Future<void> printOrder(Map<String, dynamic> order) async {
    const String head = 'ORDER DETAILS: \n\n';
    final String body = order.entries
        .map((entry) => '${entry.key}: ${entry.value}\n')
        .join('\n');
    final String toPrint = head + body;
    //todo: add pax package to print
    // PaxSdk.print(toPrint);

    if (kDebugMode) print(toPrint);
  }

  @override
  Future<void> printReceipt(String ticket) async {
    log(ticket);
  }
}
