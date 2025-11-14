import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class SSNTextField extends StatelessWidget {
  const SSNTextField({super.key, required this.formControl});
  final FormControl<dynamic> formControl;

  @override
  Widget build(BuildContext context) {
    final mask = MaskTextInputFormatter(
      mask: '###-##-####',
      initialText: formControl.value?.toString() ?? '',
      filter: {'#': RegExp('[0-9]')},
    );
    return ReactiveTextField(
      formControl: formControl,
      inputFormatters: [mask],
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'SSN',
        hintText: 'XXX-XX-XXXX',
      ),
    );
  }
}
