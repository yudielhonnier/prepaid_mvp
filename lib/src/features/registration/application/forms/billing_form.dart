// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:prepaid/src/common/forms/validators/aba_routing_number_validator.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'billing_form.gform.dart';

@ReactiveFormAnnotation(name: 'Billing')
class BillingData {
  BillingData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
        AbaRoutingNumberValidator(),
      ],
    )
    required this.abaRoutingNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.accountNumber,
  });

  int abaRoutingNumber;
  int accountNumber;
}
