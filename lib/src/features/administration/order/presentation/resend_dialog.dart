import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/send_sms_email.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';

class ResendDialog extends ConsumerWidget {
  const ResendDialog({
    super.key,
    required this.orderId,
  });
  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final provider = sendOrResendOrderProvider(orderId);
    final resendOrder = ref.watch(provider);
    final size = MediaQuery.of(context).size;
    final titleStyle = theme.textTheme.headlineSmall!
        .copyWith(color: Colors.blue, fontWeight: FontWeight.bold);
    final secondRowtitleStyle =
        theme.textTheme.labelLarge!.copyWith(fontWeight: FontWeight.bold);
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
            label: Text(l10n.close),
          ),
        ],
      ),
      content: SizedBox(
        width: size.width * 0.6,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SendSmsEmail(
              orderId: orderId,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.receipt,
                        style: titleStyle,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      resendOrder.when(
                        error: (error, stackTrace) => ServiceErrorWidget(
                          error: error.toString(),
                          isRefreshing: resendOrder.isRefreshing,
                          provider: provider,
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        data: (data) {
                          return Column(
                            children: [
                              MyRowTextWidget(
                                title: l10n.productName,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.productName,
                              ),
                              MyRowTextWidget(
                                title: l10n.country,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.productCountry,
                              ),
                              MyRowTextWidget(
                                title: l10n.accountNumber,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.phoneNumber,
                              ),
                              MyRowTextWidget(
                                title: l10n.carrier,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.carrierName,
                              ),
                              MyRowTextWidget(
                                title: l10n.amount,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.amount?.toStringAsFixed(2) ?? 0.00}',
                              ),
                              MyRowTextWidget(
                                title: l10n.tax,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.tax?.toStringAsFixed(2) ?? 0.00}',
                              ),
                              MyRowTextWidget(
                                title: l10n.total,
                                styleTitle: secondRowtitleStyle,
                                subtitle:
                                    '\$${data.total?.toStringAsFixed(2) ?? 0.00}',
                              ),
                              MyRowTextWidget(
                                title: l10n.orderNumber,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.orderNumber?.toString() ?? '',
                              ),
                              MyRowTextWidget(
                                title: l10n.merchantName,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.merchantName,
                              ),
                              MyRowTextWidget(
                                title: l10n.cashierName,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.cashierName,
                              ),
                              MyRowTextWidget(
                                title: l10n.address,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.merchantAddress,
                              ),
                              MyRowTextWidget(
                                title: l10n.merchantPhone,
                                styleTitle: secondRowtitleStyle,
                                subtitle: data.merchantPhoneNumber,
                              ),
                              MyRowTextWidget(
                                title: l10n.transactionDate,
                                styleTitle: secondRowtitleStyle,
                                subtitle: DateFormat('MMM d, y')
                                    .format(data.orderDate!),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyRowTextWidget extends StatelessWidget {
  const MyRowTextWidget({
    super.key,
    required this.title,
    this.styleTitle,
    required this.subtitle,
    this.styleSubtitle,
  });
  final String title;
  final TextStyle? styleTitle;
  final String? subtitle;
  final TextStyle? styleSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          '$title:',
          style: styleTitle,
        ),
        const SizedBox(width: 4), // Espacio entre los textos
        Expanded(
          child: Text(
            subtitle ?? '',
            style: styleSubtitle,
          ),
        ),
      ],
    );
  }
}
