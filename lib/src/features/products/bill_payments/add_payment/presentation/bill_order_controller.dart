import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/bill_form.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/order_states.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/services/add_payment_service.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'bill_order_controller.g.dart';

/// The flow to create a bill payment order is as follows:
/// 1. First collect the customer data
/// 2. Execute the create order request
/// 3. If the create order request fails, collect the extra required input data and re-execute the create order request, step 2
/// {
//     "Data": {
//         "Data": [
//             {
//                 "label": "Biller zip",
//                 "name": "products[0].extraData.billerZip",
//                 "type": "string",
//                 "description": "Biller zip field is missing",
//                 "validationErrorOptions": null
//             }
//         ],
//         "ErrorType": 0
//     },
//     "Count": 0,
//     "Status": 400,
//     "ErrorMessage": "ExtraFieldsRequired",
//     "UpdateNeeded": null
// }
/// 4. If the create order request succeeds then open the payment dialog
/// 5. When the clover payment finish successfully , execute the submit execute order request, step 6
/// 6. Execute the submit execute order request

@riverpod
class BillCreateOrderController extends _$BillCreateOrderController {
  @override
  BPOrderState build(String productId) {
    return const BPOrderIdle();
  }

  Future createOrder(
    BillPaymentRequestDataForm form,
    BillerModel biller,
  ) async {
    // Get the form data before changing the state, because the form changes when the state changes
    final data = form.model;
    final extraData = form.extraDataFormControls
        .map(
          (e) => ExtraDataModel(
            field: e.name,
            value: e.value ?? '',
          ),
        )
        .toList();

    state = const BPOrderPlacing();

    final service = ref.read(addBillPaymentServiceProvider);
    final response = await service.addPayment(
      data: data,
      extraData: extraData,
      biller: biller,
    );

    if (response.isExtraFieldsRequired) {
      state = const BPOrderExtraDataRequired();
      final extraDataList = response.extraDataModel;
      // Set extra data in form controller
      form.form.addAll({
        extraDataKey: FormGroup({
          for (final extraData in extraDataList)
            extraData.name: ExtraDataFormControl(
              name: extraData.name,
              label: extraData.label,
              description: extraData.description,
              validators: [
                const RequiredValidator(),
              ],
            ),
        }),
      });
      return;
    }

    if (response.status == 200) {
      state = const BPOrderPlaced();
      final payentOrder = response.paymentModel;
      final configuration = ref.watch(getConfigurationProvider);

      await configuration.services.order.createOrder(payentOrder);
    } else {
      state = BPOrderFailed(response.errorMessage ?? 'Unknown error');
    }
  }
}
