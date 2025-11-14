import 'package:flutter/material.dart';
import 'package:prepaid/src/common/routing/routes.dart';

void showRegistrationMethodSelection(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const RegistrationMethodSelectionDialog(),
  );
}

class RegistrationMethodSelectionDialog extends StatelessWidget {
  const RegistrationMethodSelectionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Select a registration method',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  const RelinkTerminalRoute().go(context);
                },
                child: const Text('Already have an account'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  const RegistrationRoute().go(context);
                },
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
