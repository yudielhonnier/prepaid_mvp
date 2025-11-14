// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class CheckoutTotals extends StatelessWidget {
  const CheckoutTotals({
    super.key,
    required this.entries,
  });

  final List<BaseTotalsEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final entry in entries)
          if (entry is DividerEntry)
            const Divider()
          else if (entry is ValueEntry)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AutoSizeText(entry.name, style: entry.style),
                Text(
                  '\$${entry.value.toStringAsFixed(2)}',
                  style: entry.style,
                ),
              ],
            ),
      ],
    );
  }
}

class BaseTotalsEntry {}

class DividerEntry extends BaseTotalsEntry {}

class ValueEntry extends BaseTotalsEntry {
  ValueEntry(this.name, this.value, {this.style});
  final String name;
  final double value;
  final TextStyle? style;
}
