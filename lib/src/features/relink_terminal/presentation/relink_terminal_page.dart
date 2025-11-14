import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/features/administration/serial_number/serial_number_service.dart';
import 'package:prepaid/src/features/relink_terminal/presentation/relink_terminal_form.dart';
import 'package:prepaid/src/features/relink_terminal/relink_terminal_controller.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class RelinkTerminalPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    ref.listen(
      relinkTerminalControllerProvider,
      (oldState, state) {
        if (state is AsyncError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error.toString()),
            ),
          );
        }
      },
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Relink this Terminal'),
      ),
      body: RelinkRequestDataModelFormBuilder(
        initState: (context, formModel) {
          if (kDebugMode) {
            formModel.merchantIdControl.value = '96443';
            formModel.merchantPasswordControl.value = '4wRB76A2';
          }
        },
        builder: (context, form, child) {
          return Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Consumer(
                      builder: (context, ref, child) {
                        final serialNumber = ref.watch(serialNumberProvider);
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'If you need help, please contact support',
                                ),
                                const ListTile(
                                  leading: Icon(Icons.phone),
                                  title: Text(kSupportPhone),
                                ),
                                ListTile(
                                  title: Text(l10n.serialNumber),
                                  subtitle:
                                      Text(serialNumber.asData?.value ?? ''),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(
                      height: 24,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prepaid Merchant ID',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        ReactiveTextField(
                          formControl: form.merchantIdControl,
                          keyboardType: TextInputType.number,
                          validationMessages: {
                            ValidationMessage.required: (_) =>
                                l10n.validationMsgRequired,
                          },
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.password,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        Builder(
                          builder: (context) {
                            var obscureText = true;
                            return StatefulBuilder(
                              builder: (context, setState) {
                                return ReactiveTextField(
                                  formControl: form.merchantPasswordControl,
                                  obscureText: obscureText,
                                  validationMessages: {
                                    ValidationMessage.required: (_) =>
                                        l10n.validationMsgRequired,
                                  },
                                  decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                      icon: obscureText
                                          ? const Icon(Icons.visibility)
                                          : const Icon(
                                              Icons.visibility_off,
                                            ),
                                      onPressed: () {
                                        setState(() {
                                          obscureText = !obscureText;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Consumer(
                      builder: (context, ref, child) {
                        final state =
                            ref.watch(relinkTerminalControllerProvider);

                        if (state.isLoading) {
                          return const FilledButton(
                            onPressed: null,
                            child: SizedBox.square(
                              dimension: 24,
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        return FilledButton(
                          child: const Text('Relink Terminal'),
                          onPressed: () {
                            final model = form.model;
                            ref
                                .read(relinkTerminalControllerProvider.notifier)
                                .relinkTerminal(
                                  model.merchantId,
                                  model.merchantPassword,
                                );
                          },
                        );
                      },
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
