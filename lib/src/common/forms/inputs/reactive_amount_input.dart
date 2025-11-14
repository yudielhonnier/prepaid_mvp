import 'package:currency_text_input_formatter/currency_text_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class ReactiveAmountInput extends StatelessWidget {
  const ReactiveAmountInput({
    super.key,
    this.formControlName,
    this.formControl,
    this.decoration = const InputDecoration(),
  });

  final String? formControlName;
  final FormControl<double>? formControl;
  final InputDecoration decoration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountFormatter = CurrencyTextInputFormatter(
      symbol: '',
      decimalDigits: 2,
    );

    return ReactiveTextField(
      textDirection: TextDirection.ltr,
      formControlName: formControlName,
      formControl: formControl,
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.number,
      valueAccessor: CurrencyValueAccessor(),
      inputFormatters: [amountFormatter],
      decoration: decoration.copyWith(
        prefixText: '\$',
        hintText: '0.00',
        prefixStyle: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

String formatCurrency(double value, {int fractionDigits = 2}) {
  ArgumentError.checkNotNull(value, 'value');

  // convert cents into hundreds.

  return intl.NumberFormat.currency(
    customPattern: '###,###.##',
    decimalDigits: fractionDigits,
    // using Netherlands because this country also
    // uses the comma for thousands and dot for decimal separators.
    locale: 'en_US',
  ).format(value / 100);
}

class CurrencyValueAccessor extends ControlValueAccessor<double, String> {
  @override
  String modelToViewValue(double? modelValue) {
    return modelValue == null ? '' : modelValue.toStringAsFixed(2);
  }

  @override
  double? viewToModelValue(String? viewValue) {
    if (viewValue != null) {
      try {
        final amount = intl.NumberFormat().parse(viewValue).toDouble();
        return amount;
      } catch (e) {
        return null;
      }
    } else {
      return null;
    }
  }
}
