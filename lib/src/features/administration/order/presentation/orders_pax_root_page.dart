import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/validators/time_range_validator.dart';
import 'package:prepaid/src/common/models/order_model.dart';
import 'package:prepaid/src/common/widgets/default_tab_bar_widget.dart';
import 'package:prepaid/src/features/administration/application/merchant_service.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/added_order_pax/added_order_pax_page.dart';
import 'package:prepaid/src/features/administration/order/presentation/executed_order_pax/executed_order_pax_page.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class OrderPaxRootPage extends ConsumerWidget {
  const OrderPaxRootPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final showExecutionOnlyMode =
        ref.watch(showExecutionOnlyModeProvider).value ?? false;

    return Scaffold(
      appBar: showExecutionOnlyMode
          ? null
          : AppBar(
              title: Text(l10n.orders),
              centerTitle: true,
            ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DefaultTabBarWidget(
                length: 2,
                tabs: [
                  l10n.added,
                  l10n.executed,
                ],
                views: const [
                  AddedOrderPaxPage(),
                  ExecutedOrderPaxPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
