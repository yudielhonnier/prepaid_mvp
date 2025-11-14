import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/status/no_status.dart';

class DataStatus<T> extends StatelessWidget {
  const DataStatus({
    super.key,
    required this.object,
    required this.child,
    this.noItems,
  });
  final T object;
  final Widget child;
  final Widget? noItems;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return object == null || (object is List && (object as List).isEmpty)
        ? noItems ??
            NoStatus(
              title: l10n.thereAreNoItemsToShow,
            )
        : child;
  }
}
