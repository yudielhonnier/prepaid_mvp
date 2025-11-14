import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';

void showPaymentConfirmDialog(
  BuildContext context, {
  required String productName,
  required double amount,
  required Function() onConfirm,
}) {
  showDialog(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      // final totalAmount = amount.toStringAsFixed(2);

      return AlertDialog(
        title: Text(
          l10n.doYouWantToProcessThisOrder,
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close),
            label: Text(l10n.return_),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm.call();
            },
            icon: const Icon(Icons.check),
            label: Text(l10n.yes),
          ),
        ],
      );
    },
  );
}
