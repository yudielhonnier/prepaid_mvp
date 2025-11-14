import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/interfaces/translatable_interface.dart';

enum DetailsOperation implements Translatable {
  refund,
  email,
  print;

  @override
  String translate(BuildContext context) {
    switch (this) {
      case refund:
        return context.l10n.refund;
      case email:
        return context.l10n.sendAsEmail;
      case print:
        return context.l10n.print;
    }
  }

  IconData icon() {
    switch (this) {
      case refund:
        return Icons.monetization_on_rounded;
      case email:
        return Icons.email;
      case DetailsOperation.print:
        return Icons.print;
    }
  }
}
