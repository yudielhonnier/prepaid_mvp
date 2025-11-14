import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/submit_button.dart';
import 'package:prepaid/src/features/administration/email/application/send_email_form.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

Future<void> showSendEmailOrderDialog(
  BuildContext context,
) async {
  final l10n = context.l10n;
  await showDialog(
    context: context,
    builder: (context) {
      return Consumer(
        builder: (context, ref, child) {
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
                            child: Column(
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
                                ReactiveSendEmailFormFormConsumer(
                                  builder: (context, formModel, child) {
                                    return SubmitButton(
                                      onSubmit: (map) {
                                        ref
                                            .watch(
                                          sendEmailOrderProvider.notifier,
                                        )
                                            .sendEmail(
                                          formModel.model.recipient,
                                          onSuccess: () {
                                            ToastPrepaid.showSuccess(
                                              context,
                                              message:
                                                  l10n.emailSentSuccessfully,
                                            );
                                            Navigator.of(context).pop();
                                          },
                                          onError: () {
                                            ToastPrepaid.showFailed(
                                              context,
                                              message: l10n.emailSentError,
                                            );
                                            Navigator.of(context).pop();
                                          },
                                        );
                                      },
                                      form: formModel.currentForm
                                          as AbstractControl<Object>?,
                                      provider: sendEmailOrderProvider,
                                      label: l10n.send,
                                    );
                                  },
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
