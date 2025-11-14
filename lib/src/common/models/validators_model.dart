import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class RequiredValidator extends Validator<dynamic> {
  const RequiredValidator() : super();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    return Validators.required(control);
  }
}
