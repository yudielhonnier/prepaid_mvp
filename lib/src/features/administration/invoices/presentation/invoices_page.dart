// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/features/administration/invoices/application/invoice_service.dart';
import 'package:prepaid/src/features/administration/sales_report/presentation/sales_report_page.dart';
import 'package:prepaid/src/features/images/utils.dart';
import 'package:prepaid/src/features/products/common/products.dart';
import 'package:responsive_builder/responsive_builder.dart';

class InvoicesPage extends ConsumerStatefulWidget {
  const InvoicesPage({super.key});

  @override
  ConsumerState<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends ConsumerState<InvoicesPage> {
  DateTime startDate = DateTime.now().subtract(30.days);
  DateTime endDate = DateTime.now();
  MerchantInvoice? selectedInvoice;

  void selectInvoice(MerchantInvoice invoice) {
    setState(() {
      selectedInvoice = invoice;
    });

    if (getValueForScreenType(context: context, mobile: true, tablet: false)) {
      showGeneralDialog(
        context: context,
        pageBuilder: (context, animation, secondaryAnimation) {
          return Scaffold(
            appBar: AppBar(),
            body: InvoiceView(
              invoice: invoice,
              startDate: startDate,
              endDate: endDate,
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service =
        getMerchantInvoicesProvider(startDate: startDate, endDate: endDate);
    final invoicesAsync = ref.watch(
      service,
    );

    final theme = Theme.of(context);
    final l10n = context.l10n;

    final invoiceListView = invoicesAsync.when(
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: invoicesAsync.isRefreshing,
        provider: service,
      ),
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      data: (data) {
        if (data.invoicesField.isEmpty) {
          return Center(
            child: Text(l10n.noInvoicesFound),
          );
        }
        return Column(
          children: [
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
                      firstDate: DateTime.fromMicrosecondsSinceEpoch(
                        0,
                      ),
                      lastDate: endDate,
                    );
                    if (date != null) {
                      setState(() {
                        startDate = date;
                        selectedInvoice = null;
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
                        selectedInvoice = null;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: CheckoutTotals(
                entries: [
                  ValueEntry(
                    l10n.sales,
                    data.invoicesField
                        .map((e) => e.subtotalAmountField)
                        .reduce((value, element) => element + value),
                  ),
                  ValueEntry(
                    l10n.earned,
                    data.invoicesField
                        .map((e) => e.discountAmountField)
                        .reduce((value, element) => element + value),
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.invoicesField.length,
                itemBuilder: (context, index) {
                  final invoice = data.invoicesField[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: ListTile(
                      selected: selectedInvoice == invoice,
                      tileColor:
                          theme.colorScheme.surfaceVariant.withOpacity(0.2),
                      selectedTileColor: theme.colorScheme.primaryContainer,
                      shape: selectedInvoice == invoice
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: theme.colorScheme.primary,
                                width: 2,
                              ),
                            )
                          : RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                      onTap: () {
                        selectInvoice(invoice);
                      },
                      trailing: Text(
                        '#${invoice.invoiceNumberField}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      subtitle: Text(
                        DateFormat.yMMMd().format(invoice.invoiceDateField),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      title: Text(
                        '\$${invoice.totalAmountField.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );

    return Scaffold(
      appBar: AppBar(),
      body: ResponsiveBuilder(
        builder: (context, size) {
          if (size.isTablet) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: 2,
                  child: invoiceListView,
                ),
                const SizedBox(
                  width: 16,
                ),
                Flexible(
                  flex: 3,
                  child: Consumer(
                    builder: (context, ref, child) {
                      if (selectedInvoice == null) {
                        return Center(
                          child: Text(l10n.selectAnInvoiceToViewDetails),
                        );
                      }

                      return InvoiceView(
                        invoice: selectedInvoice!,
                        startDate: startDate,
                        endDate: endDate,
                      );
                    },
                  ),
                ),
              ],
            );
          } else {
            return invoiceListView;
          }
        },
      ),
    );
  }
}

class InvoiceView extends ConsumerWidget {
  const InvoiceView({
    required this.startDate,
    required this.endDate,
    required this.invoice,
  });

  final DateTime startDate;
  final DateTime endDate;
  final MerchantInvoice invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final dateFormat = DateFormat.yMMMd();
    final service = getMerchantInvoicesDetailsProvider(
      startDate: startDate,
      endDate: endDate,
      invoiceNumber: invoice.invoiceNumberField,
    );
    final invoicesAsync = ref.watch(
      service,
    );

    return Card(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.invoice}#${invoice.invoiceNumberField}',
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(
                height: 16,
              ),
              Text(
                '${l10n.createdAt}: ${dateFormat.format(invoice.invoiceDateField)}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(
                height: 16,
              ),
              Flexible(
                child: invoicesAsync.when(
                  error: (error, stackTrace) => ServiceErrorWidget(
                    error: error.toString(),
                    isRefreshing: invoicesAsync.isRefreshing,
                    provider: service,
                  ),
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  data: (data) {
                    final invoiceDetails =
                        data.invoicesField.first.detailsField!;

                    if (invoiceDetails.isEmpty) {
                      return Center(
                        child: Text(l10n.noInvoicesDetails),
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final details in invoiceDetails)
                          InvoiceDetailsItem(details: details),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(
                height: 16,
              ),
              CheckoutTotals(
                entries: [
                  ValueEntry(
                    l10n.subtotal,
                    invoice.subtotalAmountField,
                  ),
                  ValueEntry(
                    l10n.discounted,
                    invoice.discountAmountField,
                  ),
                  DividerEntry(),
                  ValueEntry(
                    l10n.total,
                    invoice.totalAmountField,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InvoiceDetailsItem extends StatelessWidget {
  const InvoiceDetailsItem({
    super.key,
    required this.details,
  });

  final MerchantInvoiceDetails details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      color: theme.colorScheme.surface,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                FittedBox(
                  child: SizedBox(
                    width: 100,
                    child: ProductGridItem(
                      name: details.productNameField,
                      debugLabel: details.productCodeField,
                      imageName: ImageUtils.getProductImageName(
                        details.productCodeField,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 16,
                ),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              details.productNameField,
                            ),
                          ),
                          Text(
                            'ID ${details.detailIdField}',
                          ),
                        ],
                      ),
                      Text(
                        '${DateFormat('yMMMd').format(details.transactionDateTimeField)} at ${DateFormat(DateFormat.HOUR_MINUTE).format(details.transactionDateTimeField)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
            CheckoutTotals(
              entries: [
                ValueEntry(
                  l10n.denomination,
                  details.denominationField,
                ),
                ValueEntry(
                  l10n.discounted,
                  details.discountField,
                ),
                DividerEntry(),
                ValueEntry(
                  l10n.subtotal,
                  details.totalField,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
