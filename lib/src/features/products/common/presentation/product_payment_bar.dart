import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/order_totals_widget.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class ProductPaymentBar<T> extends ConsumerWidget {
  const ProductPaymentBar({
    required this.formModel,
    required this.onPayNow,
    required this.isLoading,
    required this.totals,
    this.label,
  });

  final FormModel<T> formModel;
  final Function() onPayNow;
  final ProductTotals totals;
  final bool isLoading;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      children: [
        OrderTotalsWidget(
          totals: totals,
        ),
        const SizedBox(height: 16),
        ButtonBar(
          children: [
            // Pay Now Button
            FilledButton(
              onPressed: formModel.form.valid && !isLoading ? onPayNow : null,
              child: LoadingOrChild(
                isLoading: isLoading,
                loadingColor: Theme.of(context).colorScheme.onSurface,
                child: Row(
                  children: [
                    Text(label ?? l10n.confirmOrder),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class LoadingOrChild extends StatelessWidget {
  const LoadingOrChild({
    super.key,
    required this.isLoading,
    required this.child,
    this.loadingColor,
  });

  final Color? loadingColor;
  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? Center(
            child: SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                color: loadingColor,
              ),
            ),
          )
        : child;
  }
}
