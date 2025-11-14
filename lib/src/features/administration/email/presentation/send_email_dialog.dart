import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/features/administration/email/application/send_email_form.dart';
import 'package:prepaid/src/features/administration/email/application/send_email_service.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

Future<void> showSendEmailDialog(
  BuildContext context, {
  required String subject,
  required String body,
}) async {
  final l10n = context.l10n;
  await showDialog(
    context: context,
    builder: (context) {
      return Consumer(
        builder: (context, ref, child) {
          final sendAsync = ref.watch(sendEmailServiceProvider);

          // If email is sent, close the dialog
          ref.listen(sendEmailServiceProvider, (_, newValue) {
            if (newValue.value ?? false) {
              Navigator.of(context).pop();
            }
          });

          return SendEmailFormFormBuilder(
            builder: (context, formModel, child) {
              return Center(
                child: SizedBox(
                  width: 600,
                  child: Dialog(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InputTitle(
                            title: Text(
                              l10n.whoDoYouWantToSendThisEmailTo,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: ReactiveTextField(
                                    formControl: formModel.recipientControl,
                                    autofocus: true,
                                    autofillHints: const [AutofillHints.email],
                                    decoration: const InputDecoration(
                                      prefixIcon: Icon(Icons.email),
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                sendAsync.maybeWhen(
                                  loading: () => FilledButton.icon(
                                    onPressed: null,
                                    icon: const Icon(Icons.send_rounded),
                                    label: Text(l10n.sending),
                                  ),
                                  orElse: () =>
                                      ReactiveSendEmailFormFormConsumer(
                                    builder: (context, formModel, child) {
                                      return FilledButton.icon(
                                        onPressed: formModel.form.invalid
                                            ? null
                                            : () async {
                                                await ref
                                                    .watch(
                                                      sendEmailServiceProvider
                                                          .notifier,
                                                    )
                                                    .sendEmail(
                                                      to: formModel
                                                          .model.recipient,
                                                      subject: subject,
                                                      body: body,
                                                    );
                                              },
                                        icon: const Icon(Icons.send_rounded),
                                        label: Text(l10n.send),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}
