// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:clover_sdk/clover_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/responsive_flex_builder.dart';
import 'package:prepaid/src/features/administration/email/presentation/send_email_dialog.dart';
import 'package:prepaid/src/features/administration/sales_report/application/sales_report_service.dart';

class SalesReportPage extends ConsumerStatefulWidget {
  const SalesReportPage({super.key});

  @override
  ConsumerState<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends ConsumerState<SalesReportPage> {
  DateTime startDate = DateTime.now().subtract(30.days);
  DateTime endDate = DateTime.now();
  DateTypeEnum dateType = DateTypeEnum.Today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final reportsAsync = ref.watch(
      getSalesReportProvider(
        startDate: startDate,
        endDate: endDate,
        dateType: dateType,
      ),
    );
    final selectedStyle = OutlinedButton.styleFrom(
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
    );
    final unselectedStyle = OutlinedButton.styleFrom(
      backgroundColor: theme.colorScheme.surface,
    );
    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveFlexBuilder(
        verticalBuilder: (context, children) => [
          children[0],
          SizedBox(
            height: 300,
            child: children[1],
          ),
        ],
        horizontalBuilder: (context, children) => [
          Expanded(flex: 2, child: children[0]),
          Expanded(flex: 3, child: children[1]),
        ],
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.selectAPeriod,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      OutlinedButton(
                        style: dateType == DateTypeEnum.Today
                            ? selectedStyle
                            : unselectedStyle,
                        onPressed: () {
                          setState(() {
                            dateType = DateTypeEnum.Today;
                          });
                        },
                        child: Text(l10n.todayReport.toUpperCase()),
                      ),
                      OutlinedButton(
                        style: dateType == DateTypeEnum.Week
                            ? selectedStyle
                            : unselectedStyle,
                        onPressed: () {
                          setState(() {
                            dateType = DateTypeEnum.Week;
                          });
                        },
                        child: Text(l10n.weekReport.toUpperCase()),
                      ),
                      OutlinedButton(
                        style: dateType == DateTypeEnum.Month
                            ? selectedStyle
                            : unselectedStyle,
                        onPressed: () {
                          setState(() {
                            dateType = DateTypeEnum.Month;
                          });
                        },
                        child: Text(l10n.monthReport.toUpperCase()),
                      ),
                      OutlinedButton(
                        style: dateType == DateTypeEnum.Custom
                            ? selectedStyle
                            : unselectedStyle,
                        onPressed: () {
                          setState(() {
                            dateType = DateTypeEnum.Custom;
                          });
                        },
                        child: Text(l10n.customRange.toUpperCase()),
                      ),
                      if (dateType == DateTypeEnum.Custom) ...[
                        const SizedBox(
                          height: 8,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            DatePickOutlinedButton(
                              label: Text(
                                l10n.dateFrom,
                              ),
                              date: startDate,
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: startDate,
                                  firstDate:
                                      DateTime.fromMicrosecondsSinceEpoch(
                                    0,
                                  ),
                                  lastDate: endDate,
                                );
                                if (date != null) {
                                  setState(() {
                                    startDate = date;
                                  });
                                }
                              },
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            DatePickOutlinedButton(
                              label: Text(
                                l10n.dateTo,
                              ),
                              date: endDate,
                              onPressed: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: endDate,
                                  firstDate: startDate,
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() {
                                    endDate = date;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.salesReport,
                          style: theme.textTheme.displaySmall,
                        ),
                      ),
                      IconButton.filled(
                        onPressed: reportsAsync.value == null
                            ? null
                            : () async {
                                await CloverSDK.printTextLines(
                                  reportsAsync.value!.split('^'),
                                );
                              },
                        icon: const Icon(Icons.print),
                      ),
                      IconButton.filled(
                        onPressed: () {
                          showSendEmailDialog(
                            context,
                            body: reportsAsync.value ?? '',
                            subject: l10n.salesReport,
                          );
                        },
                        icon: const Icon(Icons.email),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Flexible(
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withAlpha(200),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          reportsAsync.value ??
                              reportsAsync.error?.toString() ??
                              '...',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DatePickOutlinedButton extends StatelessWidget {
  const DatePickOutlinedButton({
    super.key,
    required this.label,
    required this.date,
    required this.onPressed,
    this.dateFormat,
  });

  final Widget label;
  final DateTime date;
  final Function()? onPressed;
  final DateFormat? dateFormat;

  @override
  Widget build(BuildContext context) {
    final dateFormat = this.dateFormat ?? DateFormat('MM/dd/yyyy');
    final theme = Theme.of(context);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: theme.colorScheme.surface,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8.0,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DefaultTextStyle(
              style: theme.textTheme.bodyMedium!,
              child: label,
            ),
            Text(
              dateFormat.format(date),
              style: theme.textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
