import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class SnnValidator extends Validator {
  const SnnValidator() : super();

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    // Validate social security

    if (control.value == null) {
      return null;
    }

    final RegExp regex = RegExp(r'^\d{3}-?\d{2}-?\d{4}$');

    if (!regex.hasMatch(control.value as String)) {
      return <String, dynamic>{ValidationMessage.pattern: true};
    }
    return null;
  }
}
