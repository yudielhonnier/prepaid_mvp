// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/denominations_input.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/forms/inputs/reactive_amount_input.dart';
import 'package:prepaid/src/common/forms/validators/phone_validator.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/payment_confirm_dialog.dart';
import 'package:prepaid/src/features/products/common/presentation/product_form_view.dart';
import 'package:prepaid/src/features/products/common/presentation/product_payment_bar.dart';
import 'package:prepaid/src/features/products/iternationals_topups/application/international_order_service.dart';
import 'package:prepaid/src/features/products/iternationals_topups/international_form.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

class InternationalFormPage extends StatelessWidget {
  const InternationalFormPage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    // In the body, create a widget that implicitly say that we are building this page
    final l10n = context.l10n;
    final hasDenominations = product.denominations.isNotEmpty &&
        double.parse(product.denominations.first) > 0.0;

    final isoCode = IsoCode.fromJson(product.countryCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.internationalTopUps),
      ),
      body: SafeArea(
        child: ProductForm(
          product: product,
          form: InternationalDataFormBuilder(
            initState: (context, formModel) {
              if (!product.askPhoneNumber) {
                formModel.phoneNumberRemove();
                formModel.confirmPhoneNumberRemove();
              } else {
                // add the country phone validator
                formModel.phoneNumberControl!.setValidators(
                  [
                    ...formModel.phoneNumberControl!.validators,
                    RPhoneValidCountryValidator(expectedCountries: [isoCode]),
                  ],
                );

                formModel.confirmPhoneNumberControl!.setValidators(
                  [
                    ...formModel.confirmPhoneNumberControl!.validators,
                    RPhoneValidCountryValidator(expectedCountries: [isoCode]),
                  ],
                );

                // set the initial value to the country code
                formModel.phoneNumberControl?.updateValue(
                  PhoneNumber(isoCode: isoCode, nsn: ''),
                );

                formModel.confirmPhoneNumberControl?.updateValue(
                  PhoneNumber(isoCode: isoCode, nsn: ''),
                );
              }

              // add the min and max validators if the product not have denominations
              if (!hasDenominations) {
                formModel.amountControl!.setValidators([
                  ...formModel.amountControl!.validators,
                  MinValidator(product.minAmount),
                  MaxValidator(product.maxAmount),
                ]);
                // formModel.amountControl.value = product.minAmount;
              } else {
                formModel.amountControl!.value =
                    double.parse(product.denominations.first);
              }
            },
            builder: (context, formModel, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (formModel.phoneNumberControl != null) ...[
                    InputTitle(
                      title: Text(l10n.mobilePhone),
                      child: ReactivePhoneFormField(
                        formControl: formModel.phoneNumberControl,
                        isCountryChipPersistent: true,
                        isCountrySelectionEnabled: false,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (formModel.confirmPhoneNumberControl != null) ...[
                    InputTitle(
                      title: Text(l10n.confirmPhoneNumber),
                      child: ReactivePhoneFormField(
                        formControl: formModel.confirmPhoneNumberControl,
                        isCountryChipPersistent: true,
                        isCountrySelectionEnabled: false,
                        textInputAction: TextInputAction.next,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (hasDenominations)
                    InputTitle(
                      title: Text(l10n.selectAmount),
                      child: DenominationsInput(
                        formControl: formModel.amountControl,
                        denominations: product.denominations,
                      ),
                    )
                  else
                    InputTitle(
                      title: Text(l10n.enterAmount),
                      child: ReactiveAmountInput(
                        formControl: formModel.amountControl,
                        decoration: InputDecoration(
                          helperText: l10n.amountInputHelperMinAndMax(
                            product.minAmount.toStringAsFixed(2),
                            product.maxAmount.toStringAsFixed(2),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  ReactiveInternationalDataFormConsumer(
                    builder: (context, form, child) {
                      final amount = form.amountControl!.value ?? 0.0;
                      return Consumer(
                        builder: (context, ref, child) {
                          final placeOrderAsync = ref.watch(
                            internationalOrderServiceProvider,
                          );
                          final totals = ProductTotals(
                            amount: amount,
                            tax:
                                ref.watch(merchantServiceProvider).value?.tax ??
                                    0,
                            fee: product.fees,
                            feeType: product.feeType,
                          );
                          return ProductPaymentBar(
                            formModel: formModel,
                            totals: totals,
                            isLoading: placeOrderAsync.isLoading,
                            onPayNow: () {
                              showPaymentConfirmDialog(
                                context,
                                productName: product.name,
                                amount: totals.total,
                                onConfirm: () {
                                  ref
                                      .read(
                                        internationalOrderServiceProvider
                                            .notifier,
                                      )
                                      .payNow(product, formModel.model);
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
