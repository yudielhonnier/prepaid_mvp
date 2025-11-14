import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';

abstract class OrderInterface {
  Future<void> processProductOrder(
    CommandResponseModel commandResponseModel,
    ProductTotals productTotals,
  );
  Future<void> processPendingProductOrder(
    OrderDetails order,
  );

  Future<void> executeOrder(
    ExecuteOrderResponseModel executeOrderResponseModel,
  );

  Future<void> createOrder(
    PaymentResponseDataModel paymentResponseDataModel,
  );

  Future<void> printOrder(
    Map<String, dynamic> order,
  );

  Future<void> printReceipt(
    String receipt,
  );
}
