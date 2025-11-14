import 'package:reactive_forms_annotations/reactive_forms_annotations.dart'
    hide MustMatchValidator;

class MustMatchValidator extends Validator<dynamic> {
  const MustMatchValidator(
    this.controlName,
    this.confirmControlName,
  ) : super();

  final String controlName;
  final String confirmControlName;

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final formGroup = control as FormGroup;
    final aControl = formGroup.findControl(controlName);
    final bControl = formGroup.findControl(confirmControlName);

    if (aControl == null || bControl == null) {
      return null;
    }

    // prioritice errors from other validators
    aControl.removeError(ValidationMessage.mustMatch);
    bControl.removeError(ValidationMessage.mustMatch);

    if (aControl.invalid || bControl.invalid) return null;

    if (aControl.value != bControl.value) {
      aControl.setErrors({ValidationMessage.mustMatch: true});
      bControl.setErrors({ValidationMessage.mustMatch: true});

      return {ValidationMessage.mustMatch: true};
    } else {
      aControl.removeError(ValidationMessage.mustMatch);
      bControl.removeError(ValidationMessage.mustMatch);
      return null;
    }
  }
}
