import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/orders/controllers/product_order_controller.dart';
import 'package:prepaid/src/features/products/common/domain/pre_order_model.dart';
import 'package:prepaid/src/features/products/tolls/toll_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transponder_order_service.g.dart';

@riverpod
class TransponderOrderService extends _$TransponderOrderService {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> payNow(
    Product product,
    TransponderResponseDataModel inquiry,
    TollAccountReloadData formModel,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preOrder = PreOrderRequestModel(
        accountNumber: formModel.transponderNumber.toString(),
        orderDate: DateTime.now().toString(),
        productMainCode: product.code,
        fees: product.fees,
        feeType: product.feeType,
        purchaseId: inquiry.inquiryReferenceNumber,
        amount: formModel.amountToReplenish,
      );

      await ref
          .read(productOrderControllerProvider.notifier)
          .processProductOrder(preOrder);
    });
  }
}
