// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

part 'relink_terminal_form.gform.dart';

@Rf()
class RelinkRequestDataModel {
  RelinkRequestDataModel({
    @RfControl(
      validators: [RequiredValidator()],
    )
    required this.merchantId,
    @RfControl(
      validators: [RequiredValidator()],
    )
    required this.merchantPassword,
  });
  final String merchantId;
  final String merchantPassword;
}
