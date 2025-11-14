// import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/orders/controllers/product_order_controller.dart';
import 'package:prepaid/src/features/products/common/domain/pre_order_model.dart';
import 'package:prepaid/src/features/products/wireless_topups/wireless_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'wireless_order_service.g.dart';

@riverpod
class WirelessOrderService extends _$WirelessOrderService {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> payNow(
    Product product,
    WirelessData formModel,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preOrder = PreOrderRequestModel(
        orderDate: DateTime.now().toString(),
        productMainCode: product.code,
        phoneNumber: product.askPhoneNumber ? formModel.phoneNumber!.nsn : null,
        fees: product.fees,
        feeType: product.feeType,
        amount: formModel.amount!,
      );

      await ref
          .read(productOrderControllerProvider.notifier)
          .processProductOrder(preOrder);
    });
  }
}
