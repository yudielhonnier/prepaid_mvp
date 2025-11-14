// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:async';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:clover_sdk/clover_sdk.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'quick_order_controller.g.dart';

@Riverpod(keepAlive: true)
class QuickOrderExecuteController extends _$QuickOrderExecuteController {
  @override
  OrderStatus build(String ticket) {
    ref.listenSelf((oldState, currentState) {
      if (oldState == state) return;
      if (state is OrderToPay) {
        _payOrder((state as OrderToPay).amount);
      }
      if (state is OrderPaid) {
        executeOrder();
      }
    });
    return OrderIdle();
  }

  Future<void> startPayment(double amount) async {
    final router = ref.read(routerProvider);
    final route = OrderRoute(ticket: ticket);
    // ignore: unawaited_futures
    router.push(route.location);
    state = OrderToPay(amount: amount);
  }

  Future<void> payOrder(
    double amount,
  ) async {
    final router = ref.read(routerProvider);
    final route = OrderRoute(ticket: ticket);
    // ignore: unawaited_futures
    router.push(route.location);
    await _payOrder(amount);
  }

  Future<void> _payOrder(double amount) async {
    state = OrderPaying(amount: amount);
    try {
      final payment = await CloverSDK.makePayment(
        amount: (amount * 100).toInt(),
        fee: 0,
        externalId: ticket, //'${addOrderResponse.ticket}:$operationId',
      );

      if (payment == null) {
        throw Exception('Payment failed');
      }

      state = OrderPaid(amount: amount);
    } catch (e) {
      state = OrderPayError(amount: amount, error: e.toString());
    }
  }

  /// This is the method that is called when the user clicks on the "Confirm Payment" button. Meaning that they knowlodge that the payment was successful and they want to execute the order.
  Future<void> confirmPayment(
    double amount,
  ) async {
    state = OrderPaid(amount: amount);
  }

  Future<void> showExecuteOrder() async {
    final router = ref.read(routerProvider);
    final route = OrderRoute(ticket: ticket);
    // ignore: unawaited_futures
    router.push(route.location);
    return executeOrder();
  }

  Future<void> executeOrder() async {
    state = OrderExecuting(paymentId: '');
    try {
      final api = ref.watch<BsApi>(apiProvider);
      final auth = await ref.watch(authControllerProvider.future);

      final int orderId = int.parse(ticket);
      // Execute order
      final results = await api.executeOrder(
        command: CommandExecuteModel(
          orderNumber: orderId,
          merchantId: auth.merchantId,
          serialNumber: auth.serialNumber,
          merchantPassword: auth.merchantPassword,
          terminalId: auth.terminalId,
          cashierNumber: '',
          operatorName: auth.name,
          softwareVersion: '0.0.0',
          updateDate: DateTime.now(),
        ),
      );

      if (results.status != 200) {
        state = OrderExecuteError(error: results.errorMessage!);
        return;
      }

      final configuration = ref.watch(getConfigurationProvider);

      await configuration.services.order.executeOrder(results);

      state = OrderExecuted(
        receipt: results.ticket!,
        orderId: orderId,
        order: results.data!,
      );
    } catch (e) {
      state = OrderExecuteError(error: e.toString());
    }
  }
}

sealed class OrderStatus {}

class OrderIdle extends OrderStatus {}

class OrderToPay extends OrderStatus {
  final double amount;
  OrderToPay({
    required this.amount,
  });
}

class OrderPaying extends OrderStatus {
  final double amount;
  OrderPaying({
    required this.amount,
  });
}

class OrderPayError extends OrderStatus {
  final double amount;
  final String error;
  OrderPayError({
    required this.error,
    required this.amount,
  });
}

class OrderPaid extends OrderStatus {
  final double amount;
  OrderPaid({required this.amount});
}

class OrderExecuting extends OrderStatus {
  final String paymentId;
  OrderExecuting({
    required this.paymentId,
  });
}

class OrderExecuteError extends OrderStatus {
  final String error;
  OrderExecuteError({
    required this.error,
  });
}

class OrderExecuted extends OrderStatus {
  final String receipt;
  final int orderId;
  final OrderModel order;
  OrderExecuted({
    required this.receipt,
    required this.orderId,
    required this.order,
  });
}
