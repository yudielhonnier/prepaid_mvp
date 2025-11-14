import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/src/common/enums/commons_enum.dart';
import 'package:prepaid/src/common/widgets/popup/popup_widget.dart';

class PopupDetailsWidget extends ConsumerWidget {
  const PopupDetailsWidget({
    super.key,
    this.onRefund,
    this.onSendEmail,
    this.onPrint,
  });
  final void Function()? onRefund;
  final void Function()? onSendEmail;
  final void Function()? onPrint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allNull = onRefund == null && onSendEmail == null && onPrint == null;

    return PopupWidget<DetailsOperation>(
      enabled: !allNull,
      onSelected: (p0) => _actions(context, p0, ref),
      items: [
        ...DetailsOperation.values.where(_isActive).map(
              (e) => PopupMenuItem<DetailsOperation>(
                value: e,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.translate(context),
                        ),
                        Icon(
                          e.icon(),
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
      icon: const Icon(Icons.more_vert),
    );
  }

  bool _isActive(DetailsOperation operation) {
    if (operation == DetailsOperation.refund && onRefund != null) return true;
    if (operation == DetailsOperation.email && onSendEmail != null) return true;
    if (operation == DetailsOperation.print && onPrint != null) return true;

    return false;
  }

  void _actions(
    BuildContext context,
    DetailsOperation operation,
    WidgetRef ref,
  ) {
    if (operation == DetailsOperation.refund && onRefund != null) {
      onRefund!.call();
    }

    if (operation == DetailsOperation.email) {
      onSendEmail!.call();
    }

    if (operation == DetailsOperation.print) {
      onPrint!.call();
    }
  }
}
