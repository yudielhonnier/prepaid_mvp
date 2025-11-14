import 'package:prepaid/src/common/forms/validators/phone_validator.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

part 'international_form.gform.dart';

@ReactiveFormAnnotation()
@FormGroupAnnotation(
  validators: [MustMatchValidator('phoneNumber', 'confirmPhoneNumber')],
)
class InternationalData {
  InternationalData({
    @FormControlAnnotation(
      validators: [
        RPhoneValidValidator(),
      ],
    )
    this.phoneNumber,
    @FormControlAnnotation(
      validators: [
        RPhoneValidValidator(),
      ],
    )
    this.confirmPhoneNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.amount,
  });

  PhoneNumber? phoneNumber;
  PhoneNumber? confirmPhoneNumber;
  double? amount;
}
