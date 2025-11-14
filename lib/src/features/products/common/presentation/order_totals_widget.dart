import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/features/products/common/application/order_totals.dart';
import 'package:prepaid/src/features/products/common/presentation/checkout_totals.dart';

class OrderTotalsWidget extends StatelessWidget {
  const OrderTotalsWidget({
    super.key,
    required this.totals,
  });

  final ProductTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return CheckoutTotals(
      entries: [
        ValueEntry(l10n.amount, totals.amount),
        ValueEntry(l10n.fee, totals.feeTotal),
        if (totals.tax != 0) ValueEntry('Tax', totals.taxTotal),
        DividerEntry(),
        ValueEntry(
          l10n.total,
          totals.total,
          style:
              theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
