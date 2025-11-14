// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:developer';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/reactive_amount_input.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:prepaid/src/common/widgets/responsive_flex.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/bill_form.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/bill_order_controller.dart';
import 'package:prepaid/src/features/products/bill_payments/add_payment/presentation/order_states.dart';
import 'package:prepaid/src/features/products/bill_payments/billers/services/bill_payments_services.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/payment_confirm_dialog.dart';
import 'package:prepaid/src/features/products/common/presentation/product_payment_bar.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

class BillPaymentFormPage extends StatelessWidget {
  const BillPaymentFormPage({
    required this.productId,
    required this.name,
    this.preloadedBiller,
  });

  final String productId;
  final String name;
  final BillerModel? preloadedBiller;

  @override
  Widget build(BuildContext context) {
    final billerProvider = getBillerProvider(
      productId: productId,
    );
    return ProviderScope(
      overrides: [
        if (preloadedBiller != null)
          billerProvider.overrideWith((ref) => preloadedBiller!),
      ],
      child: Consumer(
        builder: (context, ref, child) {
          final billerAsync = ref.watch(
            billerProvider,
          );
          return billerAsync.maybeWhen(
            data: (biller) => BillPaymentFormPageView(
              productId: productId,
              biller: biller,
            ),
            orElse: () => Scaffold(
              appBar: AppBar(
                title: const Text('Loading...'),
              ),
              body: const Center(child: CircularProgressIndicator()),
            ),
          );
        },
      ),
    );
  }
}

class BillPaymentFormPageView extends ConsumerWidget {
  const BillPaymentFormPageView({
    required this.productId,
    required this.biller,
  });

  final String productId;
  final BillerModel biller;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(billCreateOrderControllerProvider(biller.productId),
        (oldState, state) {
      if (state is BPOrderFailed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red[300],
            content: Text(state.errorMessage),
          ),
        );
      }
    });
    ref.watch(billCreateOrderControllerProvider(biller.productId));
    return Scaffold(
      appBar: AppBar(
        title: Text(biller.name),
      ),
      body: BillPaymentRequestDataFormBuilder(
        initState: (context, formModel) {
          if (kDebugMode) {
            formModel.nameControl.value = 'Tony Test';
            formModel.emailControl.value = 'test@gmail.com';
            formModel.phoneControl?.value =
                const PhoneNumber(isoCode: IsoCode.US, nsn: '7864700170');
            formModel.accountNoControl.value = '1234567890';
            formModel.accountConfirmNoControl.value = '1234567890';
          }
        },
        builder: (context, form, child) {
          return Consumer(
            builder: (context, ref, child) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: BillerForm(
                        biller: biller,
                        form: form,
                      ),
                    ),
                    _CheckoutWidget(
                      productId: productId,
                      biller: biller,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _CheckoutWidget extends ConsumerWidget {
  const _CheckoutWidget({
    required this.productId,
    required this.biller,
  });

  final String productId;
  final BillerModel biller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState =
        ref.watch(billCreateOrderControllerProvider(productId));
    return ReactiveBillPaymentRequestDataFormConsumer(
      builder: (context, form, child) {
        final fee = form.selectedproductControl.value?.mSRPFee ?? 0;
        final totals = ProductTotals(
          amount: form.amountControl.value ?? 0,
          tax: 0,
          fee: (form.selectedproductControl.value?.isFixedFee ?? false
                  ? fee / 100
                  : fee)
              .toDouble(),
          feeType:
              form.selectedproductControl.value?.isFixedFee ?? false ? 1 : 0,
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ProductPaymentBar(
            totals: totals,
            label: 'Verify & Pay',
            onPayNow: () {
              showPaymentConfirmDialog(
                context,
                productName: biller.name,
                amount: totals.total,
                onConfirm: () {
                  ref
                      .read(
                        billCreateOrderControllerProvider(productId).notifier,
                      )
                      .createOrder(
                        form,
                        biller,
                      );
                },
              );
            },
            formModel: form,
            isLoading: paymentState is BPOrderPlacing,
          ),
        );
      },
    );
  }
}

class BillerForm extends ConsumerWidget {
  const BillerForm({
    super.key,
    required this.biller,
    required this.form,
  });

  final BillerModel biller;
  final BillPaymentRequestDataForm form;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // ignore: unused_local_variable
    final theme = Theme.of(context);

    ref.listen(billCreateOrderControllerProvider(biller.productId),
        (oldState, state) {
      if (state is BPOrderPlacing) {
        form.form.markAsDisabled();
      } else {
        form.form.markAsEnabled();
      }
    });

    for (final control in form.form.controls.entries) {
      log('${control.key} ${control.value.status} ${control.value.value}');
    }
    if (form.form.controls['extraData'] != null) {
      log(
        'extraData form: ${(form.form.controls['extraData']! as FormGroup).controls.entries.map((e) => '${e.key} ${e.value.status}').join(', ')}',
      );
    }

    ref.watch(billCreateOrderControllerProvider(biller.productId));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ResponsiveFlex(
          children: [
            Flexible(
              child: FocusTraversalGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name
                    ReactiveTextField(
                      formControl: form.nameControl,
                      keyboardType: TextInputType.name,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validationMessages: {
                        ValidationKeys.required: (_) =>
                            l10n.theFieldIsRequired(l10n.customerName),
                      },
                      decoration: InputDecoration(
                        labelText: l10n.customerName,
                      ),
                    ),
                    // Email
                    ReactiveTextField(
                      formControl: form.emailControl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validationMessages: {
                        ValidationKeys.required: (_) =>
                            l10n.theFieldIsRequired(l10n.customerEmail),
                        ValidationKeys.email: (_) => l10n.invalidEmailAddress,
                      },
                      decoration: InputDecoration(
                        labelText: l10n.customerEmail,
                        hintText: 'example@email.com',
                      ),
                    ),
                    // Mobile Phone
                    ReactivePhoneFormField(
                      showFlagInInput: false,
                      isCountrySelectionEnabled: false,
                      formControl: form.phoneControl,
                      validationMessages: {
                        ValidationKeys.required: (_) =>
                            l10n.theFieldIsRequired(l10n.mobilePhone),
                        ValidationKeys.phone: (error) =>
                            l10n.invalidPhoneNumber,
                      },
                      decoration: InputDecoration(
                        labelText: l10n.mobilePhone,
                      ),
                    ),
                    // Account Number
                    ReactiveTextField(
                      formControl: form.accountNoControl,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      validationMessages: {
                        ValidationKeys.required: (_) =>
                            l10n.theFieldIsRequired(l10n.accountNumber),
                        ValidationKeys.mustMatch: (_) =>
                            l10n.valueMustMatchConfirmation,
                      },
                      decoration: InputDecoration(
                        labelText: l10n.accountNumber,
                      ),
                    ),

                    // Confirm Account Number
                    ReactiveTextField(
                      formControl: form.accountConfirmNoControl,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      validationMessages: {
                        ValidationKeys.required: (_) =>
                            l10n.theFieldIsRequired(l10n.accountNumber),
                        ValidationKeys.mustMatch: (_) =>
                            l10n.valueMustMatchConfirmation,
                      },
                      decoration: InputDecoration(
                        labelText: l10n.confirmAccountNumber,
                      ),
                    ),
                  ]
                      .map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8.0,
                          ),
                          child: e,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox.square(
              dimension: 16,
            ),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Payment Speed

                  ReactiveDropdownField(
                    formControl: form.selectedproductControl,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectPaymentSpeed,
                      hintText: l10n.none,
                    ),
                    onChanged: (control) {
                      form.tenderTypeValueUpdate(null);
                    },
                    items: [
                      for (final option in biller.productChoices)
                        DropdownMenuItem(
                          value: option,
                          child: Text(
                            option.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                  // Tender Type
                  ReactiveFormField(
                    formControl: form.selectedproductControl,
                    builder: (state) {
                      return ReactiveDropdownField<String>(
                        readOnly: state.control.value == null,
                        formControl: form.tenderTypeControl,
                        decoration: InputDecoration(
                          labelText: l10n.selectTenderType,
                          hintText: l10n.none,
                        ),
                        validationMessages: {
                          ValidationKeys.required: (_) =>
                              l10n.theFieldIsRequired(l10n.tenderType),
                        },
                        hint: Text(l10n.selectOne),
                        items: (state.control.value?.allowedTenderTypes ?? [])
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: FittedBox(
                                  child: Text(
                                    e,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  //
                  ReactiveAmountInput(
                    formControl: form.amountControl,
                  ),
                ]
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8.0,
                        ),
                        child: e,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),

        // Extra Fields
        if (form.extraDataFormControls.isNotEmpty) ...[
          const SizedBox(
            height: 16,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Extra Data Required',
              textAlign: TextAlign.start,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Column(
            // This refresh the form widget if any extra data is added or removed
            key: ValueKey(form.extraData),
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final extraControl in form.extraDataFormControls)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ReactiveTextField(
                    formControl: extraControl,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: extraControl.label,
                      helperText: extraControl.description,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
        ],
      ],
    );
  }
}

class ExtraDataValueAccessor
    extends ControlValueAccessor<ExtraDataModel, String> {
  ExtraDataValueAccessor(this.field);

  final String field;

  @override
  String modelToViewValue(ExtraDataModel? modelValue) {
    return modelValue?.value ?? '';
  }

  @override
  ExtraDataModel? viewToModelValue(String? viewValue) {
    if (viewValue != null) {
      return ExtraDataModel(field: field, value: viewValue);
    } else {
      return null;
    }
  }
}
