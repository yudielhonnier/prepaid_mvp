import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';

Future<bool?> showBinaryDialog(
  BuildContext context, {
  required String title,
  required String text,
  required String actionText,
  required void Function() onAction,
}) {
  final textTheme = Theme.of(context).textTheme;
  final l10n = context.l10n;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              text,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  child: Text(l10n.cancel),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 20),
                ElevatedButton(
                  child: Text(actionText),
                  onPressed: () {
                    Navigator.pop(context);
                    onAction.call();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
