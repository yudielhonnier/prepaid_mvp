import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class AbaRoutingNumberValidator extends Validator<dynamic> {
  const AbaRoutingNumberValidator() : super();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    int checksum = 0;
    int len = 0;
    int sum = 0;
    int mod = 0;

    len = control.value.toString().length;
    if (len != 9) {
      return <String, dynamic>{ValidationKeys.minLength: 9};
    }
    try {
      final newString = control.value.toString().substring(len - 1);
      checksum = int.parse(newString);
      sum = 7 *
              (int.parse(control.value.toString()[0]) +
                  int.parse(control.value.toString()[3]) +
                  int.parse(control.value.toString()[6])) +
          3 *
              (int.parse(control.value.toString()[1]) +
                  int.parse(control.value.toString()[4]) +
                  int.parse(control.value.toString()[7])) +
          9 *
              (int.parse(control.value.toString()[2]) +
                  int.parse(control.value.toString()[5]));

      mod = sum % 10;
      if (mod == checksum) {
        return null;
      }
    } catch (e) {
      return <String, dynamic>{ValidationKeys.invalid: true};
    }

    return <String, dynamic>{ValidationKeys.invalid: true};
  }
}
