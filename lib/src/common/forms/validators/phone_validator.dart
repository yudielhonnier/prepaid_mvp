// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

abstract class RPhoneValidator extends Validator<PhoneNumber> {
  const RPhoneValidator() : super();

  PhoneNumberInputValidator get validator;

  @override
  Map<String, dynamic>? validate(AbstractControl<PhoneNumber?> control) {
    if (control.value == null) return null;

    final error = validator.call(control.value);

    if (error != null) {
      return <String, dynamic>{ValidationKeys.phone: error};
    }

    return null;
  }
}

class RPhoneRequiredValidator extends RPhoneValidator {
  const RPhoneRequiredValidator() : super();

  @override
  PhoneNumberInputValidator get validator => PhoneValidator.required();
}

class RPhoneInvalidValidator extends RPhoneValidator {
  const RPhoneInvalidValidator() : super();
  @override
  PhoneNumberInputValidator get validator =>
      PhoneValidator.invalid(allowEmpty: false);
}

class RPhoneValidValidator extends RPhoneValidator {
  const RPhoneValidValidator() : super();
  @override
  PhoneNumberInputValidator get validator =>
      PhoneValidator.valid(allowEmpty: false);
}

class RPhoneValidCountryValidator extends RPhoneValidator {
  const RPhoneValidCountryValidator({
    required this.expectedCountries,
  });

  final List<IsoCode> expectedCountries;
  @override
  PhoneNumberInputValidator get validator =>
      PhoneValidator.validCountry(expectedCountries);
}
