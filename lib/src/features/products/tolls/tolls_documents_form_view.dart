import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/gen/assets.gen.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/inputs/input_title.dart';
import 'package:prepaid/src/common/models/product.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/checkout_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/payment_confirm_dialog.dart';
import 'package:prepaid/src/features/products/common/presentation/product_form_view.dart';
import 'package:prepaid/src/features/products/common/presentation/product_payment_bar.dart';
import 'package:prepaid/src/features/products/tolls/application/document_order_service.dart';
import 'package:prepaid/src/features/products/tolls/application/document_service.dart';
import 'package:prepaid/src/features/products/tolls/toll_form.dart';
import 'package:prepaid/src/features/products/tolls/tolls_form_page.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class TollsDocumentPaymentFormPage extends ConsumerWidget {
  const TollsDocumentPaymentFormPage({super.key, required this.product});

  final Product product;

  List<ImageProvider> getImagesByCarrier(String carrier) {
    if (carrier == 'SUNPASS') {
      return [
        Assets.images.tips.sUNPASSDocs1,
        Assets.images.tips.sUNPASSDocs2,
        Assets.images.tips.sUNPASSDocs3,
      ].map((e) => e.provider()).toList();
    } else {
      return [
        Assets.images.tips.cFXTOLLSDocs1,
        Assets.images.tips.cFXTOLLSDocs2,
      ].map((e) => e.provider()).toList();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // In the body, create a widget that implicitly say that we are building this page
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final inquiryAsync = ref.watch(tollDocumentInquiryServiceProvider);
    final paymentAsync = ref.watch(documentOrderServiceProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.documentPayment),
      ),
      body: SafeArea(
        child: ProductForm(
          product: product,
          form: TollDocumentPaymentDataFormBuilder(
            initState: (context, formModel) {
              formModel.payAllControl.value = false;
              // if (kDebugMode) {
              //   formModel.documentIdControl.value = 'P0479441';
              //   formModel.confirmDocumentIdControl.value = 'P0479441';
              //   formModel.licencePlateNumberControl.value = '1234567890';
              // }
            },
            builder: (context, formModel, child) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Before Inquiry
                  InputTitle(
                    title: RichText(
                      text: TextSpan(
                        text: l10n.documentId,
                        style: theme.textTheme.titleSmall,
                        children: [
                          TextSpan(
                            text: l10n.whereToFindThis,
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                showGallery(
                                  context,
                                  images:
                                      getImagesByCarrier(product.carrierName),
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
                      formControl: formModel.documentIdControl,
                      textInputAction: TextInputAction.next,
                      onChanged: (control) {
                        ref.invalidate(tollDocumentInquiryServiceProvider);
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  InputTitle(
                    title: Text(l10n.confirmDocumentId),
                    child: ReactiveTextField(
                      formControl: formModel.confirmDocumentIdControl,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(height: 4),
                  InputTitle(
                    title: Text(l10n.licencePlateNumber),
                    child: ReactiveTextField(
                      formControl: formModel.licencePlateNumberControl,
                      textInputAction: TextInputAction.done,
                      onChanged: (control) {
                        ref.invalidate(tollDocumentInquiryServiceProvider);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Inquiry Dependency
                  ReactiveTollDocumentPaymentDataFormConsumer(
                    builder: (context, formModel, child) {
                      return Consumer(
                        builder: (context, ref, child) {
                          return inquiryAsync.when(
                            error: (error, stackTrace) {
                              return ServiceErrorWidget(
                                error: error.toString(),
                                isRefreshing: inquiryAsync.isRefreshing,
                                provider: tollDocumentInquiryServiceProvider,
                              );
                            },
                            loading: () => const FilledButton(
                              onPressed: null,
                              child: SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            data: (inquiry) {
                              // Before Inquiry

                              if (inquiry == null) {
                                return FilledButton(
                                  onPressed: () {
                                    ref
                                        .read(
                                          tollDocumentInquiryServiceProvider
                                              .notifier,
                                        )
                                        .inquiryDocument(
                                          product: product,
                                          documentNumber: formModel
                                              .documentIdControl.value!,
                                          licensePlate: formModel
                                              .licencePlateNumberControl.value!,
                                        );
                                  },
                                  child: Text(l10n.checkDocument),
                                );
                              }

                              // After the inquiry
                              final requestedDocument =
                                  inquiry.responseParameters!.requestedDocument;

                              // Document not found, show error
                              if (requestedDocument == null) {
                                return FilledButton(
                                  onPressed: () {
                                    ref
                                        .read(
                                          tollDocumentInquiryServiceProvider
                                              .notifier,
                                        )
                                        .inquiryDocument(
                                          product: product,
                                          documentNumber: formModel
                                              .documentIdControl.value!,
                                          licensePlate: formModel
                                              .licencePlateNumberControl.value!,
                                        );
                                  },
                                  child: Text(l10n.checkDocument),
                                );
                              }

                              final unpaidDocuments =
                                  inquiry.responseParameters!.unpaidDocuments;
                              final isPayAll =
                                  formModel.payAllControl.value ?? false;
                              final totals = ProductTotals(
                                amount: isPayAll
                                    ? requestedDocument.amount
                                    : inquiry.responseParameters!
                                        .unpaidDocumentsTotalAmount,
                                tax: ref
                                        .watch(merchantServiceProvider)
                                        .value
                                        ?.tax ??
                                    0,
                                fee: product.fees,
                                feeType: product.feeType,
                              );

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InputTitle(
                                    title: Text(
                                      'Select a Payment Method',
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    child: OverflowBar(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(4.0),
                                          child: PaymentDocumentSelectionButton(
                                            onPressed: () {
                                              formModel.payAllControl.value =
                                                  false;
                                            },
                                            isSelected: !isPayAll,
                                            child: InputTitle(
                                              title: const AutoSizeText(
                                                'Only Requested Document',
                                              ),
                                              child: Column(
                                                children: [
                                                  CheckoutTotals(
                                                    entries: [
                                                      ValueEntry(
                                                        '${requestedDocument.documentNumber} (${requestedDocument.type.name})',
                                                        requestedDocument
                                                            .amount,
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (unpaidDocuments.length > 1)
                                          Padding(
                                            padding: const EdgeInsets.all(4.0),
                                            child:
                                                PaymentDocumentSelectionButton(
                                              onPressed: () {
                                                formModel.payAllControl.value =
                                                    true;
                                              },
                                              isSelected: isPayAll,
                                              child: InputTitle(
                                                title: const Text(
                                                  'All Unpaid Documents',
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CheckoutTotals(
                                                      entries: [
                                                        ...unpaidDocuments.map(
                                                          (e) => ValueEntry(
                                                            '${e.documentNumber} (${e.type.name})',
                                                            e.amount,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 16,
                                  ),
                                  ProductPaymentBar(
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
                                                documentOrderServiceProvider
                                                    .notifier,
                                              )
                                              .payDocument(
                                                product,
                                                inquiry.responseParameters!,
                                                isPayAll,
                                                formModel.model,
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

class PaymentDocumentSelectionButton extends StatelessWidget {
  const PaymentDocumentSelectionButton({
    super.key,
    required this.isSelected,
    required this.child,
    required this.onPressed,
  });

  final Widget child;
  final bool isSelected;
  final Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MaterialButton(
      onPressed: onPressed,
      elevation: 4,
      color: Color.alphaBlend(
        theme.colorScheme.surface,
        theme.colorScheme.surfaceTint.withAlpha(100),
      ),
      shape: RoundedRectangleBorder(
        side: isSelected
            ? BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              )
            : BorderSide.none,
        borderRadius: BorderRadius.circular(
          16,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 8,
        ),
        child: child,
      ),
    );
  }
}
