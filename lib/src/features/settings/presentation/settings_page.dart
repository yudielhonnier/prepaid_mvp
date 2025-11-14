import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/logging/logger.dart';
import 'package:prepaid/src/common/models/user_preferences.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/initialization/initialization_service.dart';
import 'package:prepaid/src/features/settings/services/preferences_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preferencesAsync = ref.watch(preferencesControllerProvider);

    final configuration = ref.watch(getConfigurationProvider);

    final showExecutionOnlyMode = configuration.executionOnlyMode.defaultValue;

    final allowAddProductsValue =
        ref.watch(showExecutionOnlyModeProvider).value ??
            configuration.executionOnlyMode.defaultValue;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: preferencesAsync.when(
        error: (error, stackTrace) => Center(
          child: Text(error.toString()),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        data: (preferences) {
          final brightness = MediaQuery.of(context).platformBrightness;
          final themeValue = brightness == Brightness.dark ? 2 : 1;
          var textScale = preferences.textScale;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      value: preferences.theme == ThemeMode.system
                          ? themeValue == ThemeMode.dark.index
                          : preferences.theme == ThemeMode.dark,
                      onChanged: (value) {
                        ref
                            .read(preferencesControllerProvider.notifier)
                            .setMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                      title: Text(
                        l10n.darkMode,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (showExecutionOnlyMode)
                      SwitchListTile(
                        value: !allowAddProductsValue, //the allow
                        onChanged: (value) {
                          ref
                              .read(getMerchantServiceProvider.notifier)
                              .toggleAllowExecuteMode();

                          ref
                              .read(initializationServiceProvider.notifier)
                              .forceUpdate();
                        },
                        title: Text(
                          l10n.allowAddProducts,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: InputTitle(
                        title: Text(
                          l10n.languages,
                          style: theme.textTheme.titleMedium,
                        ),
                        child: SizedBox(
                          width: 200,
                          child: DropdownButtonFormField(
                            value: preferences.locale.languageCode,
                            onChanged: (value) {
                              if (value != null) {
                                ref
                                    .read(
                                      preferencesControllerProvider.notifier,
                                    )
                                    .setLanguage(value);
                              }
                            },
                            items: const [
                              DropdownMenuItem(
                                value: 'en',
                                child: Text('English'),
                              ),
                              DropdownMenuItem(
                                value: 'es',
                                child: Text('Español'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Slider for text scale factor
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          return InputTitle(
                            title: Text(
                              l10n.textSize,
                              style: theme.textTheme.titleMedium,
                            ),
                            child: SizedBox(
                              width: 200,
                              child: Slider(
                                value: textScale,
                                onChanged: (value) {
                                  setState(() {
                                    textScale = value;
                                  });
                                },
                                onChangeEnd: (value) {
                                  ref
                                      .read(
                                        preferencesControllerProvider.notifier,
                                      )
                                      .setTextScale(value);
                                },
                                min: 1,
                                max: 1.2,
                                label: preferences.textScale.toStringAsFixed(1),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    if (!kReleaseMode)
                      Column(
                        children: [
                          const SizedBox(
                            height: 16,
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              showLogsDialog(context);
                            },
                            icon: const Icon(Icons.report),
                            label: const Text('See Logs'),
                          ),
                        ],
                      ),

                    // if (showExecutionOnlyMode)
                    Column(
                      children: [
                        const SizedBox(
                          height: 16,
                        ),
                        FilledButton(
                          child: Text(l10n.allowAddProducts),
                          onPressed: () {
                            ref
                                .read(getMerchantServiceProvider.notifier)
                                .toggleAllowExecuteMode();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

void showLogsDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        title: const Text('Logs'),
        content: Consumer(
          builder: (context, ref, child) {
            final logs = ref.watch(getLogsProvider);
            return ColoredBox(
              color: theme.colorScheme.surface,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Text(logs.value ?? '...'),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => throw Exception('Test Exception ;)'),
            child: const Text('Test Exception'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}
