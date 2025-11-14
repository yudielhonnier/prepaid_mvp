// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class DenominationsInput extends ReactiveFocusableFormField<double, double> {
  DenominationsInput({
    super.key,
    super.formControlName,
    super.formControl,
    required List<String> denominations,
  }) : super(
          builder: (field) {
            final control = field.control;
            final denominationList =
                denominations.map((e) => double.parse(e)).toList();
            denominationList.sort((a, b) => a.compareTo(b));
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final denomination in denominationList)
                  ChoiceChip(
                    selected: field.value == denomination,
                    labelPadding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    label: Text(denomination.toStringAsFixed(2)),
                    onSelected: (value) {
                      if (value) {
                        control.value = denomination;
                      }
                    },
                  ),
              ],
            );
          },
        );
}
