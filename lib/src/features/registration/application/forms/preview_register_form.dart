// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'preview_register_form.gform.dart';

@ReactiveFormAnnotation(name: 'PreviewRegister')
class PreviewRegisterData {
  PreviewRegisterData({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
        EqualsValidator(true),
      ],
    )
    required this.consent,
  });

  bool consent;
}
