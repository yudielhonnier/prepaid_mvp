// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/aba_routing_number_input.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/forms/inputs/ssn_text_field.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/features/registration/application/forms/account_form.dart';
import 'package:prepaid/src/features/registration/application/forms/bill_payment_application_form.dart';
import 'package:prepaid/src/features/registration/application/forms/billing_form.dart';
import 'package:prepaid/src/features/registration/application/forms/preview_register_form.dart';
import 'package:prepaid/src/features/registration/application/merchant_info_service.dart';
import 'package:prepaid/src/features/registration/application/registration_service.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

enum RegistrationSteps {
  account,
  billing,
  billPayment,
  review,
}

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key});

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  int step = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(registrationServiceProvider, (previous, next) {
      if (next.hasError) {
        showSupportDialog(context);
      } else if (next.hasValue && next.value!) {
        const HomeRoute().go(context);
        // Congratulate the user for registering
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text(l10n.registrationSuccessTitle),
              content: Text(l10n.registrationSuccessBody),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Ok'),
                ),
              ],
            );
          },
        );
      }
    });
    return BillPaymentApplicationDataFormBuilder(
      builder: (context, billPaymentFormModel, child) {
        return BillingFormBuilder(
          builder: (context, billingFormModel, child) {
            return RegisterAccountFormBuilder(
              builder: (context, accountFormModel, child) {
                return PreviewRegisterFormBuilder(
                  builder: (context, previewFormModel, child) {
                    return Consumer(
                      builder: (context, ref, child) {
                        // Listen to the merchant info provider and update the form
                        ref.listen(getMerchantInfoProvider, (previous, next) {
                          if (!next.hasValue) return;
                          final info = next.value!;
                          log(info.toString());
                          if (info.name != null) {
                            accountFormModel.businessNameControl.updateValue(
                              info.name,
                            );
                          }
                          if (info.phone != null) {
                            accountFormModel.phoneNumberControl.updateValue(
                              PhoneNumber.parse(
                                info.phone!,
                                callerCountry: IsoCode.US,
                                destinationCountry: IsoCode.US,
                              ),
                            );
                          }
                          // This email is not accurate
                          // if (info.email != null) {
                          //   accountFormModel.emailControl.updateValue(
                          //     info.email,
                          //   );
                          // }
                          if (info.zipCode != null) {
                            accountFormModel.zipCodeControl.updateValue(
                              int.tryParse(info.zipCode!),
                            );
                          }

                          if (info.abaNumber != null) {
                            billingFormModel.abaRoutingNumberControl
                                .updateValue(
                              int.tryParse(info.abaNumber!),
                            );
                          }
                          if (info.ddaNumber != null) {
                            billingFormModel.accountNumberControl.updateValue(
                              int.tryParse(info.ddaNumber!),
                            );
                          }
                        });
                        final rStep = RegistrationSteps.values[step];

                        final steps = [
                          Step(
                            isActive: true,
                            state: switch (rStep) {
                              RegistrationSteps.account => StepState.editing,
                              RegistrationSteps.billing => StepState.complete,
                              RegistrationSteps.billPayment =>
                                StepState.complete,
                              RegistrationSteps.review => StepState.complete,
                            },
                            title: const Text('Business Information'),
                            content: AccountFormWidget(form: accountFormModel),
                          ),
                          Step(
                            isActive: true,
                            state: switch (rStep) {
                              RegistrationSteps.account => StepState.indexed,
                              RegistrationSteps.billing => StepState.editing,
                              RegistrationSteps.billPayment =>
                                StepState.complete,
                              RegistrationSteps.review => StepState.complete,
                            },
                            title: const Text('About your Bank'),
                            content: BillingFormWidget(form: billingFormModel),
                          ),
                          Step(
                            isActive: true,
                            state: switch (rStep) {
                              RegistrationSteps.account => StepState.indexed,
                              RegistrationSteps.billing => StepState.indexed,
                              RegistrationSteps.billPayment =>
                                StepState.editing,
                              RegistrationSteps.review => StepState.complete,
                            },
                            title: const Text('Bill Payments (Optional)'),
                            content: BillPaymentApplicationFormWidget(
                              formModel: billPaymentFormModel,
                            ),
                          ),
                          Step(
                            isActive: true,
                            state: switch (rStep) {
                              RegistrationSteps.account => StepState.indexed,
                              RegistrationSteps.billing => StepState.indexed,
                              RegistrationSteps.billPayment =>
                                StepState.indexed,
                              RegistrationSteps.review => StepState.editing,
                            },
                            title: const Text('Review & Submit'),
                            content: PreviewApplicationFormWidget(
                              accountForm: accountFormModel,
                              billingForm: billingFormModel,
                              billPaymentForm: billPaymentFormModel,
                              previewFormModel: previewFormModel,
                            ),
                          ),
                        ];

                        return Scaffold(
                          appBar: AppBar(
                            leading: IconButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      title: Text(l10n.areYouSure),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                          child: Text(l10n.cancel),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            const HomeRoute().go(context);
                                          },
                                          child: Text(l10n.yes),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              icon: const Icon(Icons.arrow_back),
                            ),
                            title: const Text('Register Merchant'),
                          ),
                          body: SafeArea(
                            child: Stepper(
                              currentStep: step,
                              onStepContinue: () {
                                setState(() {
                                  step++;
                                });
                              },
                              onStepCancel: () {
                                setState(() {
                                  step--;
                                });
                              },
                              controlsBuilder: (context, details) {
                                return ReactiveBillPaymentApplicationDataFormConsumer(
                                  builder:
                                      (context, billPaymentFormModel, child) {
                                    return ReactiveRegisterAccountFormConsumer(
                                      builder:
                                          (context, accountFormModel, child) {
                                        return ReactivePreviewRegisterFormConsumer(
                                          builder: (
                                            context,
                                            previewFormModel,
                                            child,
                                          ) {
                                            return ReactiveBillingFormConsumer(
                                              builder: (
                                                context,
                                                billingFormModel,
                                                child,
                                              ) {
                                                final rStep = RegistrationSteps
                                                    .values[step];
                                                final isValidStep =
                                                    switch (rStep) {
                                                  RegistrationSteps.account =>
                                                    accountFormModel.form.valid,
                                                  RegistrationSteps.billing =>
                                                    billingFormModel.form.valid,
                                                  RegistrationSteps
                                                        .billPayment =>
                                                    !(billPaymentFormModel
                                                                .wantServiceControl
                                                                .value ??
                                                            false) ||
                                                        billPaymentFormModel
                                                            .form.valid,
                                                  RegistrationSteps.review =>
                                                    previewFormModel.form.valid,
                                                };
                                                return Row(
                                                  children: [
                                                    if (rStep !=
                                                        RegistrationSteps
                                                            .account)
                                                      TextButton(
                                                        onPressed: details
                                                            .onStepCancel,
                                                        child: const Text(
                                                          'Previous',
                                                        ),
                                                      ),
                                                    if (rStep !=
                                                        RegistrationSteps
                                                            .review)
                                                      FilledButton(
                                                        onPressed: isValidStep
                                                            ? details
                                                                .onStepContinue
                                                            : null,
                                                        child: const Text(
                                                          'Continue',
                                                        ),
                                                      )
                                                    else
                                                      Consumer(
                                                        builder: (
                                                          context,
                                                          ref,
                                                          child,
                                                        ) {
                                                          return FilledButton(
                                                            onPressed: isValidStep &&
                                                                    !ref
                                                                        .watch(
                                                                          registrationServiceProvider,
                                                                        )
                                                                        .isLoading
                                                                ? () {
                                                                    ref
                                                                        .read(
                                                                          registrationServiceProvider
                                                                              .notifier,
                                                                        )
                                                                        .register(
                                                                          accountFormModel
                                                                              .model,
                                                                          billingFormModel
                                                                              .model,
                                                                          billPaymentFormModel.form.valid
                                                                              ? billPaymentFormModel.model
                                                                              : null,
                                                                        );
                                                                  }
                                                                : null,
                                                            child: ref
                                                                    .watch(
                                                                      registrationServiceProvider,
                                                                    )
                                                                    .isLoading
                                                                ? const SizedBox
                                                                    .square(
                                                                    dimension:
                                                                        16,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  )
                                                                : const Text(
                                                                    'Register Merchant',
                                                                  ),
                                                          );
                                                        },
                                                      ),
                                                  ],
                                                );
                                              },
                                            );
                                          },
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                              steps: steps,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class AccountFormWidget extends StatelessWidget {
  const AccountFormWidget({
    super.key,
    required this.form,
  });

  final RegisterAccountForm form;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputTitle(
          title: const Text('Business Name'),
          child: ReactiveTextField(
            formControl: form.businessNameControl,
            textCapitalization: TextCapitalization.words,
          ),
        ),
        InputTitle(
          title: const Text('Resale Certificate'),
          child: ReactiveTextField(
            formControl: form.resaleCertificateControl,
            decoration: const InputDecoration(
              hintText: '12345-67890-AB',
            ),
          ),
        ),
        Row(
          children: [
            Flexible(
              flex: 2,
              child: InputTitle(
                title: const Text('Phone Number'),
                child: ReactivePhoneFormField(
                  formControl: form.phoneNumberControl,
                  isCountrySelectionEnabled: false,
                  showFlagInInput: false,
                  decoration: const InputDecoration(
                    hintText: '(123)-4567-8901',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: InputTitle(
                title: const Text('Zip Code'),
                child: ReactiveTextField(
                  formControl: form.zipCodeControl,
                ),
              ),
            ),
          ],
        ),
        InputTitle(
          title: const Text('Email Address'),
          child: ReactiveTextField(
            formControl: form.emailControl,
            decoration: const InputDecoration(
              hintText: 'email@yourbusiness.com',
            ),
          ),
        ),
        InputTitle(
          title: const Text('Contact Person Name'),
          child: ReactiveTextField(
            formControl: form.personNameControl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Typically the owner',
            ),
          ),
        ),
        InputTitle(
          title: const Text('Promo Code (Optional)'),
          child: ReactiveTextField(
            formControl: form.promoCodeControl,
            textCapitalization: TextCapitalization.words,
          ),
        ),
      ]
          .expand(
            (element) => [
              element,
              const SizedBox(height: 8),
            ],
          )
          .toList(),
    );
  }
}

class BillPaymentApplicationFormWidget extends StatelessWidget {
  const BillPaymentApplicationFormWidget({
    super.key,
    required this.formModel,
  });

  final BillPaymentApplicationDataForm formModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.billPaymentNonActiveTitle,
          style: theme.textTheme.bodyLarge,
        ),
        ReactiveRadioListTile(
          formControl: formModel.wantServiceControl,
          value: true,
          title: Text(
            'Yes, I want to start the application.',
            style: theme.textTheme.bodyLarge,
          ),
        ),
        ReactiveRadioListTile(
          formControl: formModel.wantServiceControl,
          value: false,
          title: Text(
            'No. I do not want to start the application right now.',
            style: theme.textTheme.bodyLarge,
          ),
        ),
        ReactiveBillPaymentApplicationDataFormConsumer(
          builder: (context, formModel, child) {
            if (!(formModel.wantServiceControl.value ?? false)) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                SSNTextField(
                  key: const ValueKey('ssn'),
                  formControl: formModel.ssnControl,
                ),
                const SizedBox(
                  height: 16,
                ),
                ListTile(
                  titleAlignment: ListTileTitleAlignment.titleHeight,
                  onTap: () {
                    formModel.consentControl.updateValue(
                      !(formModel.consentControl.value ?? false),
                    );
                  },
                  leading: SizedBox.shrink(
                    child: ColoredBox(
                      color: Colors.red,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: ReactiveCheckbox(
                          formControl: formModel.consentControl,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    l10n.billPaymentNonActiveDescription,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            );
          },
        ),
      ]
          .expand(
            (element) => [
              element,
              const SizedBox(height: 8),
            ],
          )
          .toList(),
    );
  }
}

class BillingFormWidget extends StatelessWidget {
  const BillingFormWidget({
    super.key,
    required this.form,
  });

  final BillingForm form;

  @override
  Widget build(BuildContext context) {
    // final l10n = context.l10n;
    // final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputTitle(
          title: const Text('Aba Routing Number (9 Digits)'),
          child: AbaRoutingTextField(
            formControl: form.abaRoutingNumberControl,
          ),
        ),
        InputTitle(
          title: const Text('Account Number'),
          child: ReactiveTextField(
            formControl: form.accountNumberControl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: '123456789'),
          ),
        ),
      ]
          .expand(
            (element) => [
              element,
              const SizedBox(height: 8),
            ],
          )
          .toList(),
    );
  }
}

class PreviewApplicationFormWidget extends StatelessWidget {
  const PreviewApplicationFormWidget({
    super.key,
    required this.billPaymentForm,
    required this.billingForm,
    required this.accountForm,
    required this.previewFormModel,
  });

  final BillPaymentApplicationDataForm billPaymentForm;
  final BillingForm billingForm;
  final RegisterAccountForm accountForm;
  final PreviewRegisterForm previewFormModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final termsOfServiceWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 600,
          child: Text(
            '''
This registration serves as an Application to become a "Merchant" or authorized user of the Prepaid App, enabling the Clover to sell Prepaid Products and Services "Prepaid." By applying, you are authorizing Blackstone America, Inc "Blackstone" and its authorized affiliates to conduct a personal or business consumer report about the applicant and/or business from a consumer and/or commercial credit reporting agency.

You also agree to allow Blackstone to debit your designated bank account via ACH in the amount of no more than \$0.01 to confirm the designated bank account prior to approval (test transaction*). The test transaction amount will be credited back to the designated bank account within 3-5 business days. Once approved, Merchant agrees to sell according to the Terms of Service available on www.blackstoneonline.com.

Merchant will earn discounts on each product sold according to the schedule listed in the Settings section of the App, under "My Account." Merchant further authorizes Blackstone to perform ACH debits to the designated bank account on a daily basis as needed for any open invoices relating to Prepaid Sales processed through use of the App. For more information, please email support@blackstoneonline.com or call 305 718 2570.

I agree to the terms of service''',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        ListTile(
          onTap: () {
            previewFormModel.consentControl.updateValue(
              !(previewFormModel.consentControl.value ?? false),
            );
          },
          leading: SizedBox.shrink(
            child: ColoredBox(
              color: Colors.red,
              child: ReactiveCheckbox(
                formControl: previewFormModel.consentControl,
              ),
            ),
          ),
          title: Text(
            'I agree to the terms of service',
            style: theme.textTheme.bodyLarge,
          ),
        ),
      ],
    );
    final previewWidget = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Business Information', style: theme.textTheme.titleMedium),
              InputTitle(
                title: const Text('Name'),
                child: Text(
                  accountForm.businessNameControl.value ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              InputTitle(
                title: const Text('Email'),
                child: Text(
                  accountForm.emailControl.value ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              InputTitle(
                title: const Text('Phone'),
                child: Text(
                  accountForm.phoneNumberControl.value?.nsn ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              InputTitle(
                title: const Text('Zip Code'),
                child: Text(
                  accountForm.zipCodeControl.value?.toString() ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              InputTitle(
                title: const Text('Contact Name'),
                child: Text(
                  accountForm.personNameControl.value ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bank Account', style: theme.textTheme.titleMedium),
              InputTitle(
                title: const Text('Aba Routing Number'),
                child: Text(
                  billingForm.abaRoutingNumberControl.value?.toString() ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              InputTitle(
                title: const Text('Account Number'),
                child: Text(
                  billingForm.accountNumberControl.value?.toString() ?? '',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(height: 16),
              Text('Bill Payment', style: theme.textTheme.titleMedium),
              InputTitle(
                title: const Text('Want Bill Payment'),
                child: Text(
                  billPaymentForm.wantServiceControl.value ?? false
                      ? 'Yes'
                      : 'No',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              if (billPaymentForm.wantServiceControl.value ?? false)
                InputTitle(
                  title: const Text('SSN'),
                  child: Text(
                    billPaymentForm.ssnControl.value?.toString() ?? '',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
            ],
          ),
        ),
      ]
          .expand(
            (element) => [
              element,
              const SizedBox(height: 8),
            ],
          )
          .toList(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            previewWidget,
            const SizedBox(height: 16),
            termsOfServiceWidget,
          ],
        ),
      ],
    );
  }
}
