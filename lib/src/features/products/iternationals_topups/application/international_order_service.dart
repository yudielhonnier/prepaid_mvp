import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/orders/controllers/product_order_controller.dart';
import 'package:prepaid/src/features/products/common/domain/pre_order_model.dart';
import 'package:prepaid/src/features/products/iternationals_topups/international_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'international_order_service.g.dart';

@riverpod
class InternationalOrderService extends _$InternationalOrderService {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> payNow(
    Product product,
    InternationalData formModel,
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
