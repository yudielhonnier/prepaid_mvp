import 'package:flutter/services.dart';

class DecimalTextInputFormatter extends TextInputFormatter {
  DecimalTextInputFormatter() : _decimalRegExp = RegExp(r'^\d*\.?\d{0,2}$');
  final RegExp _decimalRegExp;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_decimalRegExp.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}
