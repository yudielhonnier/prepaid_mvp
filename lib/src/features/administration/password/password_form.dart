import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'password_form.gform.dart';

@ReactiveFormAnnotation()
class AdministrationPassword {
  AdministrationPassword({
    @FormControlAnnotation(
      validators: [RequiredValidator()],
    )
    this.password = '',
  });

  String password;
}
