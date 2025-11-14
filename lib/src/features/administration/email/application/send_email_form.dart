import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'send_email_form.gform.dart';

@ReactiveFormAnnotation()
class SendEmailForm {
  SendEmailForm({
    @FormControlAnnotation(
      validators: [
        RequiredValidator(),
        EmailValidator(),
      ],
    )
    required this.recipient,
  });

  String recipient;
}
