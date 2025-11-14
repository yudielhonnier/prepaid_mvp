import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class AbaRoutingTextField extends StatelessWidget {
  const AbaRoutingTextField({super.key, required this.formControl});
  final FormControl<dynamic> formControl;

  @override
  Widget build(BuildContext context) {
    final mask = MaskTextInputFormatter(
      mask: '#########',
      filter: {'#': RegExp('[0-9]')},
    );
    return ReactiveTextField(
      formControl: formControl,
      inputFormatters: [mask],
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        hintText: '123456789',
      ),
    );
  }
}
