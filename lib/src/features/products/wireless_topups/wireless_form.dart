// ignore_for_file: public_member_api_docs, sort_constructors_first
// import 'package:prepaid/src/common/forms/validators/phone_validator.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

part 'wireless_form.gform.dart';

@ReactiveFormAnnotation()
@FormGroupAnnotation(
  validators: [MustMatchValidator('phoneNumber', 'confirmPhoneNumber')],
)
@immutable
class WirelessData {
  const WirelessData({
    @FormControlAnnotation(
        // validators: [
        //    RPhoneValidValidator(),
        // ],
        )
    this.phoneNumber,
    @FormControlAnnotation(
        // validators: [
        //    RPhoneValidValidator(),
        // ],
        )
    this.confirmPhoneNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.amount,
  });

  final PhoneNumber? phoneNumber;
  final PhoneNumber? confirmPhoneNumber;
  final double? amount;

  @override
  bool operator ==(covariant WirelessData other) {
    if (identical(this, other)) return true;

    return other.phoneNumber == phoneNumber &&
        other.confirmPhoneNumber == confirmPhoneNumber &&
        other.amount == amount;
  }

  @override
  int get hashCode =>
      phoneNumber.hashCode ^ confirmPhoneNumber.hashCode ^ amount.hashCode;
}
