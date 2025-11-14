import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:go_router/go_router.dart';
import 'package:prepaid/l10n/l10n.dart';

Future<void> showMarkDownDialog(
  BuildContext context, {
  required String data,
}) {
  final l10n = context.l10n;

  return showDialog(
    context: context,
    builder: (context) {
      return Center(
        child: Material(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(8),
                  ),
                  color: Theme.of(context).colorScheme.surfaceVariant,
                ),
                height: MediaQuery.of(context).size.height,
                child: Markdown(
                  data: data,
                ),
              ),
              Positioned(
                bottom: 40,
                left: MediaQuery.of(context).size.width / 3,
                right: MediaQuery.of(context).size.width / 3,
                child: FilledButton(
                  child: Text(l10n.goBack),
                  onPressed: () {
                    context.pop();
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
