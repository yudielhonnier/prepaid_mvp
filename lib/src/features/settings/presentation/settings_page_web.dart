import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/formatter/double_formatter.dart';
import 'package:prepaid/src/common/local/implementations/drift/dependencies.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/common/widgets/submit_button.dart';
import 'package:prepaid/src/features/settings/services/preferences_provider.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class SettingsPageWeb extends ConsumerStatefulWidget {
  const SettingsPageWeb({super.key});

  @override
  ConsumerState<SettingsPageWeb> createState() => _SettingsPageWebState();
}

class _SettingsPageWebState extends ConsumerState<SettingsPageWeb>
    with AutomaticKeepAliveClientMixin {
  late FormGroup form;

  @override
  void initState() {
    ref.listenManual(getSettingsProvider, (_, next) {
      if (next.value == null) return;
      final settings = next.value!.data!;
      form.updateValue({
        'SmallReceipt': settings.smallReceipt,
        'Tax': settings.tax,
        'ConfirmPhone': settings.confirmPhone,
        'PaxTerminalAsPrinter': settings.paxTerminalAsPrinter,
      });
    });
    form = FormGroup(
      {
        'SmallReceipt': FormControl<bool>(value: false),
        'Tax': FormControl<double>(),
        'ConfirmPhone': FormControl<bool>(value: false),
        'PaxTerminalAsPrinter': FormControl<bool>(value: false),
      },
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    final titleTheme = theme.titleLarge;
    final settings = ref.watch(getSettingsProvider);
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: settings.when(
          error: (error, stackTrace) => ServiceErrorWidget(
            error: error.toString(),
            isRefreshing: settings.isRefreshing,
            provider: getSettingsProvider,
          ),
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          data: (data) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 350),
                      child: ReactiveForm(
                        formGroup: form,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.printer,
                              style: titleTheme,
                            ),
                            SwitchListTile(
                              value: form.control('SmallReceipt').value as bool,
                              onChanged: (p0) {
                                setState(
                                  () {
                                    form
                                        .control('SmallReceipt')
                                        .updateValue(p0);
                                  },
                                );
                              },
                              title: Text(l10n.smallReceipt),
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Text(
                              l10n.merchantTax,
                              style: titleTheme,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 16.0),
                                    child: Text(
                                      l10n.salesTax,
                                      style: theme.bodyLarge,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                Flexible(
                                  child: ReactiveTextField(
                                    formControl:
                                        form.control('Tax') as FormControl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: l10n.tax,
                                    ),
                                    inputFormatters: [
                                      DecimalTextInputFormatter(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Text(
                              l10n.confirmTelephoneNumber,
                              style: titleTheme,
                            ),
                            SwitchListTile(
                              value: form.control('ConfirmPhone').value as bool,
                              onChanged: (p0) {
                                setState(
                                  () {
                                    form
                                        .control('ConfirmPhone')
                                        .updateValue(p0);
                                  },
                                );
                              },
                              title: Text(l10n.confirmTelephone),
                            ),
                            const SizedBox(
                              height: 16,
                            ),
                            Text(
                              l10n.paxTerminalAsPrinter,
                              style: titleTheme,
                            ),
                            SwitchListTile(
                              value: form.control('PaxTerminalAsPrinter').value
                                  as bool,
                              onChanged: (p0) {
                                setState(
                                  () {
                                    form
                                        .control('PaxTerminalAsPrinter')
                                        .updateValue(p0);
                                  },
                                );
                              },
                              title: Text(l10n.setPaxTerminalAsPrinter),
                            ),
                            const SizedBox(
                              height: 32,
                            ),
                            SubmitButtonSave(
                              onSuccess: (conf) {},
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  // TODO: implement wantKeepAlive
  bool get wantKeepAlive => true;
}

class SubmitButtonSave extends ConsumerWidget {
  const SubmitButtonSave({
    super.key,
    required this.onSuccess,
  });
  final void Function(ConfigurationModel) onSuccess;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    return SubmitButton(
      onSubmit: (map) async {
        final model = SaveSettingsModel.fromJson(map);
        await ref.read(settingsSaveProvider.notifier).save(
          model,
          (conf) {
            onSuccess.call(conf);
          },
        );
        ref.invalidate(merchantLocalRepositoryProvider);
      },
      label: l10n.saveSettings,
      provider: settingsSaveProvider,
      form: form,
    );
  }
}
