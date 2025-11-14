import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class GreaterThanValidator<T extends num> extends Validator<T> {
  const GreaterThanValidator(this.min) : super();

  final T min;

  @override
  Map<String, dynamic>? validate(AbstractControl<T> control) {
    if (control.value != null) {
      if (control.value!.compareTo(min) <= 0) {
        return <String, dynamic>{ValidationMessage.min: true};
      }
    }
    return null;
  }
}
