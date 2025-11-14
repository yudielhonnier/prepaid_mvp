// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:prepaid/src/common/forms/validators/phone_validator.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

part 'account_form.gform.dart';

@ReactiveFormAnnotation(name: 'RegisterAccount')
class RegisterAccountData {
  RegisterAccountData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.businessName,
    @FormControlAnnotation(
      validators: [
        RPhoneRequiredValidator(),
        RPhoneValidValidator(),
      ],
    )
    required this.phoneNumber,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.email,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.zipCode,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.personName,
    @FormControlAnnotation() required this.promoCode,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    required this.resaleCertificate,
  });

  String businessName;
  PhoneNumber phoneNumber;
  String email;
  int zipCode;
  String personName;
  String? promoCode;
  String resaleCertificate;
}
