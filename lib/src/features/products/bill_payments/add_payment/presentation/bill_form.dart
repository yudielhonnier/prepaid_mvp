// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:prepaid/src/common/forms/validators/phone_validator.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

part 'bill_form.gform.dart';

@ReactiveFormAnnotation()
@FormGroupAnnotation(
  validators: [MustMatchValidator('accountNo', 'accountConfirmNo')],
)
class BillPaymentRequestData {
  BillPaymentRequestData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.name = '',
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
        EmailValidator(),
      ],
    )
    this.email = '',
    @FormControlAnnotation(
      validators: [
        RPhoneRequiredValidator(),
        RPhoneValidValidator(),
      ],
    )
    this.phone,
    @FormControlAnnotation() this.tenderType,
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.accountNo = '',
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
      ],
    )
    this.accountConfirmNo = '',
    @FormControlAnnotation<double>(
      validators: [
        GreaterThanValidator(0.0),
      ],
    )
    this.amount = 0.00,
    @FormControlAnnotation() required this.selectedproduct,
  });

  String name;
  String email;
  PhoneNumber? phone;
  String accountNo;
  String accountConfirmNo;
  double amount;
  BillerProductModel selectedproduct;
  String? tenderType;
}

class ExtraDataFormControl extends FormControl<String> {
  ExtraDataFormControl({
    required this.name,
    required this.label,
    required this.description,
    super.validators = const [],
    super.value = '',
  }) : super();

  final String name;
  final String label;
  final String description;
}

const String extraDataKey = 'extraData';

extension BillPaymentRequestDataFormX on BillPaymentRequestDataForm {
  List<ExtraDataFormControl> get extraDataFormControls {
    final extraForm = form.findControl(extraDataKey) as FormGroup?;
    if (extraForm == null) {
      return [];
    }

    return extraForm.controls.values
        .map((value) => value as ExtraDataFormControl)
        .toList();
  }

  FormGroup? get extraData {
    final extraForm = form.findControl(extraDataKey) as FormGroup?;
    return extraForm;
  }
}
