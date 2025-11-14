import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/dependencies.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/bill_form.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'add_payment_service.g.dart';

@Riverpod(keepAlive: true)
BillPaymentService addBillPaymentService(AddBillPaymentServiceRef ref) {
  return BillPaymentService(ref);
}

class BillPaymentService {
  BillPaymentService(this.ref);

  final Ref ref;

  /// Add a payment to the order
  /// This method will return a [PaymentResponseModel] with the result of the payment.
  /// If the payment is successful, the [PaymentResponseModel] will contain the payment details.
  /// If the payment is not successful, the [PaymentResponseModel] will contain the error details.
  /// The [isValidationOnly] parameter is used to indicate if the payment should be executed or just validated
  Future<PaymentResponseModel> addPayment({
    required BillPaymentRequestData data,
    required List<ExtraDataModel> extraData,
    required BillerModel biller,
    bool isValidationOnly = true,
  }) async {
    final auth = await ref.read(authControllerProvider.future);
    final PaymentModel payments = PaymentModel(
      amount: (data.amount * 100).ceil() + data.selectedproduct.mSRPFee,
      tenderType: data.tenderType!,
    );

    final PaymentProductModel products = PaymentProductModel(
      accountNo: data.accountNo,
      amount: (data.amount * 100).ceil(),
      consumerFee: data.selectedproduct.mSRPFee,
      productChoiceId: data.selectedproduct.id,
      productId: biller.productId,
      extraData: extraData,
    );

    final PaymentSubmitRequestModel submitModel = PaymentSubmitRequestModel(
      email: data.email,
      phone: data.phone!.nsn,
      name: data.name,
      biller: biller.name,
      // This is a hack to don't execute the payment inmediately
      validationOnlyPayment: isValidationOnly,
      products: [products],
      payments: [payments],
      deliveryType: '',
      merchantId: auth.merchantId,
      serialNumber: auth.serialNumber,
      merchantPassword: auth.merchantPassword,
      terminalId: auth.terminalId,
    );

    final api = ref.read<BsApi>(apiProvider);
    final response = await api.submitPayment(payment: submitModel);
    return response;
  }
}
