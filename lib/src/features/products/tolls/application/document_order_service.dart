import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/orders/controllers/product_order_controller.dart';
import 'package:prepaid/src/features/products/common/domain/pre_order_model.dart';
import 'package:prepaid/src/features/products/tolls/toll_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_order_service.g.dart';

@riverpod
class DocumentOrderService extends _$DocumentOrderService {
  @override
  Future<void> build() async {
    return;
  }

  Future<void> payDocument(
    Product product,
    DocumentResponseParametersModel inquiry,
    bool payAll,
    TollDocumentPaymentData formModel,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final preOrder = PreOrderRequestModel(
        accountNumber: inquiry.requestedDocument!.documentNumber,
        orderDate: DateTime.now().toString(),
        productMainCode: product.code,
        hasSunPassDocuments: true,
        fees: product.fees,
        feeType: product.feeType,
        purchaseId: inquiry.inquiryReferenceNumber,
        licensePlate: formModel.licencePlateNumber,
        paymentKeyWord: payAll ? 'All' : 'Single',
        amount: payAll
            ? inquiry.requestedDocument!.amount
            : inquiry.unpaidDocumentsTotalAmount,
      );

      await ref
          .read(productOrderControllerProvider.notifier)
          .processProductOrder(preOrder);
    });
  }
}
