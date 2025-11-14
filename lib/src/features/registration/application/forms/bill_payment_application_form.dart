// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:prepaid/src/common/forms/validators/ssn_validator.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'bill_payment_application_form.gform.dart';

@ReactiveFormAnnotation()
class BillPaymentApplicationData {
  BillPaymentApplicationData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.wantService = true,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
        SnnValidator(),
      ],
    )
    this.ssn = '',
    @FormControlAnnotation(
      validators: [EqualsValidator(true)],
    )
    this.consent = false,
  });

  bool wantService;
  String ssn;
  bool consent;
}
