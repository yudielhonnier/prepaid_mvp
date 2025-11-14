import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/features/administration/password/password_form.dart';
import 'package:prepaid/src/features/administration/password/password_validation_service.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

void showAdminstrationPasswordDialog(BuildContext context) {
  showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;

      bool obscureText = true;
      return AdministrationPasswordFormBuilder(
        builder: (context, formModel, child) {
          return Consumer(
            builder: (context, ref, child) {
              final authAsync = ref.watch(passwordValidationServiceProvider);
              ref.listen(passwordValidationServiceProvider, (previous, next) {
                if (next.isLoading) return;
                if (next.hasValue && next.value != null) {
                  if (next.value!) {                   
                    Navigator.of(context).pop(next.value);
                  } else {
                    formModel.passwordControl.setErrors(
                      {'invalidPassword': l10n.validationMsgInvalidPassword},
                    );
                    formModel.passwordControl.markAsTouched();
                  }
                }
              });

              return Center(
                child: SizedBox(
                  width: 500,
                  child: Dialog(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StatefulBuilder(
                            builder: (context, setState) {
                              return InputTitle(
                                title: Text(l10n.cashierNumberOrPassword),
                                child: ReactiveTextField(
                                  formControl: formModel.passwordControl,
                                  autofocus: true,
                                  obscureText: obscureText,
                                  validationMessages: {
                                    'invalidPassword': (error) =>
                                        l10n.validationMsgInvalidPassword,
                                  },
                                  decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          obscureText = !obscureText;
                                        });
                                      },
                                      icon: Icon(
                                        obscureText
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          ButtonBar(
                            children: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(l10n.cancel),
                              ),
                              ReactiveAdministrationPasswordFormConsumer(
                                builder: (context, form, child) {
                                  return authAsync.maybeWhen(
                                    loading: () {
                                      return const TextButton(
                                        onPressed: null,
                                        child: SizedBox.square(
                                          dimension: 16,
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                    },
                                    orElse: () {
                                      return TextButton(
                                        onPressed: form.form.invalid
                                            ? null
                                            : () {
                                                ref
                                                    .read(
                                                      passwordValidationServiceProvider
                                                          .notifier,
                                                    )
                                                    .verifyPassword(
                                                      form.model.password,
                                                    );
                                              },
                                        child: Text(l10n.access),
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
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
