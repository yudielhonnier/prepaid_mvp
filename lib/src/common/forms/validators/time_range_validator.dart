import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class TimeRangeValidator extends Validator<dynamic> {
  const TimeRangeValidator(
    this.startDate,
    this.endDate,
  ) : super();

  final String startDate;
  final String endDate;

  @override
  Map<String, dynamic>? validate(AbstractControl<dynamic> control) {
    final formGroup = control as FormGroup;
    final aControl = formGroup.findControl(startDate);
    final bControl = formGroup.findControl(endDate);

    if (aControl == null || bControl == null) {
      return null;
    }

    final a = aControl.value as DateTime;
    final b = bControl.value as DateTime;

    if (a.isAfter(b)) {
      return {
        'time_range': {
          'start': a,
          'end': b,
        },
      };
    }

    return null;
  }
}
