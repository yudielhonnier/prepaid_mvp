import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/gen/assets.gen.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/forms/inputs/reactive_amount_input.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/payment_confirm_dialog.dart';
import 'package:prepaid/src/features/products/common/presentation/product_form_view.dart';
import 'package:prepaid/src/features/products/common/presentation/product_payment_bar.dart';
import 'package:prepaid/src/features/products/tolls/application/transponder_order_service.dart';
import 'package:prepaid/src/features/products/tolls/application/transponder_service.dart';
import 'package:prepaid/src/features/products/tolls/toll_form.dart';
import 'package:prepaid/src/features/products/tolls/tolls_form_page.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class TollAccountReloadFormPage extends ConsumerWidget {
  const TollAccountReloadFormPage({super.key, required this.product});

  final Product product;

  List<ImageProvider> getImagesByCarrier(String carrier) {
    if (carrier == 'SUNPASS') {
      return [
        Assets.images.tips.sUNPASSTrans1,
        Assets.images.tips.sUNPASSTrans2,
        Assets.images.tips.sUNPASSTrans3,
      ].map((e) => e.provider()).toList();
    } else {
      return [
        Assets.images.tips.cFXTOLLSTrans1,
        Assets.images.tips.cFXTOLLSTrans2,
        Assets.images.tips.cFXTOLLSTrans3,
      ].map((e) => e.provider()).toList();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In the body, create a widget that implicitly say that we are building this page
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final inquiryAsync = ref.watch(tollTransponderInquiryServiceProvider);
    final paymentAsync = ref.watch(transponderOrderServiceProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountReload),
      ),
      body: SafeArea(
        child: ProductForm(
          product: product,
          form: TollAccountReloadDataFormBuilder(
            initState: (context, formModel) {
              // formModel.transponderNumberControl.value = 0279943805102;
              // formModel.confirmTransponderNumberControl.value = 0279943805102;
            },
            builder: (context, formModel, child) {
              return Consumer(
                builder: (context, ref, child) {
                  ref.listen(
                    tollTransponderInquiryServiceProvider,
                    (previous, next) {
                      if (next.value != null) {
                        formModel.amountToReplenishControl.setValidators(
                          [
                            const RequiredValidator(),
                            MinValidator(
                              next.value!.responseParameters!
                                  .minimumAmountToLoad,
                            ),
                          ],
                        );
                      }
                    },
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // This is the first input
                      InputTitle(
                        title: RichText(
                          text: TextSpan(
                            text: l10n.transponderNumber,
                            style: theme.textTheme.titleSmall,
                            children: [
                              TextSpan(
                                text: l10n.whereToFindThis,
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    showGallery(
                                      context,
                                      images: getImagesByCarrier(
                                        product.carrierName,
                                      ),
                                    );
                                  },
                                style: const TextStyle(
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: ReactiveTextField(
                          formControl: formModel.transponderNumberControl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          onChanged: (control) {
                            ref.invalidate(
                              tollTransponderInquiryServiceProvider,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 4),
                      InputTitle(
                        title: Text(l10n.confirmTransponderNumber),
                        child: ReactiveTextField(
                          formControl:
                              formModel.confirmTransponderNumberControl,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.send,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ReactiveTollAccountReloadDataFormConsumer(
                        builder: (context, formModel, child) {
                          return inquiryAsync.when(
                            loading: () => const ButtonBar(
                              children: [
                                FilledButton(
                                  onPressed: null,
                                  child: SizedBox.square(
                                    dimension: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            error: (error, stackTrace) => ServiceErrorWidget(
                              error: error.toString(),
                              isRefreshing: inquiryAsync.isRefreshing,
                              provider: tollTransponderInquiryServiceProvider,
                            ),
                            data: (response) {
                              if (response == null) {
                                // Before the inquiry
                                return ButtonBar(
                                  children: [
                                    FilledButton(
                                      onPressed: formModel
                                                  .transponderNumberControl
                                                  .valid &&
                                              formModel
                                                  .confirmTransponderNumberControl
                                                  .valid
                                          ? () {
                                              ref
                                                  .read(
                                                    tollTransponderInquiryServiceProvider
                                                        .notifier,
                                                  )
                                                  .inquiryTransponder(
                                                    product: product,
                                                    transporderNumber: formModel
                                                        .transponderNumberControl
                                                        .value
                                                        .toString(),
                                                  );
                                            }
                                          : null,
                                      child: Text(l10n.executeInquiry),
                                    ),
                                  ],
                                );
                              }
                              // After the inquiry
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Card(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0,
                                        vertical: 8,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${l10n.currentBalance}: ${response.responseParameters!.currentBalance.toStringAsFixed(2)}',
                                          ),
                                          Text(
                                            '${l10n.minAmountToLoad}: ${response.responseParameters!.minimumAmountToLoad.toStringAsFixed(2)}',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  InputTitle(
                                    title: Text(l10n.amountToReplenish),
                                    child: ReactiveAmountInput(
                                      formControl:
                                          formModel.amountToReplenishControl,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  ReactiveTollAccountReloadDataFormConsumer(
                                    builder: (context, formModel, child) {
                                      final totals = ProductTotals(
                                        amount: formModel
                                                .amountToReplenishControl
                                                .value ??
                                            0,
                                        tax: ref
                                                .watch(merchantServiceProvider)
                                                .value
                                                ?.tax ??
                                            0,
                                        fee: product.fees,
                                        feeType: product.feeType,
                                      );
                                      return ProductPaymentBar(
                                        formModel: formModel,
                                        totals: totals,
                                        isLoading: paymentAsync.isLoading,
                                        onPayNow: () {
                                          showPaymentConfirmDialog(
                                            context,
                                            productName: product.name,
                                            amount: totals.total,
                                            onConfirm: () async {
                                              await ref
                                                  .read(
                                                    transponderOrderServiceProvider
                                                        .notifier,
                                                  )
                                                  .payNow(
                                                    product,
                                                    response
                                                        .responseParameters!,
                                                    formModel.model,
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
                          );
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
