import 'dart:math';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pluto_grid_plus/pluto_grid_plus.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:prepaid/src/common/models/order_model.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/common/widgets/submit_button.dart';
import 'package:prepaid/src/common/widgets/table_widget.dart';
import 'package:prepaid/src/features/administration/cashier/application/cashier_service.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/show_binary_dialog.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/resend_dialog.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/main_products/application/main_products_service.dart';
import 'package:printing/printing.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class OrdersPageWeb extends ConsumerStatefulWidget {
  const OrdersPageWeb({super.key});

  @override
  ConsumerState<OrdersPageWeb> createState() => _OrdersPageWebState();
}

class _OrdersPageWebState extends ConsumerState<OrdersPageWeb>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OrderFilter(),
            SizedBox(height: 16),
            _DownloadAndSendEmail(),
            SizedBox(height: 16),
            Expanded(child: _TableOrders()),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _OrderFilter extends ConsumerStatefulWidget {
  const _OrderFilter();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _OrderFilterState();
}

class _OrderFilterState extends ConsumerState<_OrderFilter> {
  late FormGroup form;

  @override
  void initState() {
    final filter = ref.read(orderFilterPProvider);
    ref.listenManual(orderFilterPProvider, (_, next) {
      form.updateValue({
        'startDate': next.startDate,
        'endDate': next.endDate,
        'productCategory': next.productCategory,
        'cashierName': next.cashierName,
      });
    });
    form = FormGroup(
      {
        'startDate': FormControl<DateTime>(
          validators: [Validators.required],
          value: filter.startDate,
        ),
        'endDate': FormControl<DateTime>(
          validators: [Validators.required],
          value: filter.endDate,
        ),
        'productCategory': FormControl<String>(
          validators: [Validators.required],
          value: filter.productCategory,
        ),
        'cashierName': FormControl<String>(
          validators: [Validators.required],
          value: filter.cashierName,
        ),
      },
      validators: [const TimeRangeValidator('startDate', 'endDate')],
    );

    super.initState();
  }

  //if the values of reactive dropdown or the reactive datepicker change, this function is trigger
  void onChanged(FormControl formControl) {
    final formGroupChanged = formControl.parent;

    final modelChanged = OrderFilterModel.fromJson(
      formGroupChanged!.value! as Map<String, dynamic>,
    );

    ref.read(orderFilterPProvider.notifier).update(modelChanged);
    ref.invalidate(getallordersProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMerchant =
        ref.watch(authControllerProvider).value?.isMerchant ?? false;

    return ReactiveForm(
      formGroup: form,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          _reactiveDatePicker(
            context: context,
            formControl: form.control('startDate') as FormControl<DateTime>,
            hintText: l10n.dateFrom,
            onChanged: onChanged,
          ),
          _reactiveDatePicker(
            context: context,
            formControl: form.control('endDate') as FormControl<DateTime>,
            hintText: l10n.dateTo,
            onChanged: onChanged,
          ),
          FilledButton(
            style: const ButtonStyle(
              backgroundColor: MaterialStatePropertyAll(Colors.white),
              foregroundColor: MaterialStatePropertyAll(Colors.blue),
            ),
            onPressed: () {
              ref.read(orderFilterPProvider.notifier).today();
            },
            child: Text(l10n.today),
          ),
          _reactiveDropDown(
            context: context,
            elements: ref.watch(mainProductsServiceProvider).value?.data ?? [],
            labelText: l10n.productCategory,
            formControl: form.control('productCategory') as FormControl<String>,
          ),
          if (isMerchant)
            _reactiveDropDown(
              context: context,
              elements: ['MANAGER'] +
                  (ref
                          .watch(getallcashiersProvider)
                          .asData
                          ?.value
                          .map((e) => e.name)
                          .toList() ??
                      []),
              labelText: l10n.cashierName,
              formControl: form.control('cashierName') as FormControl<String>,
            ),
        ],
      ),
    );
  }

  Widget _reactiveDropDown({
    required BuildContext context,
    required FormControl<String> formControl,
    String? labelText,
    required List<String> elements,
  }) {
    final size = MediaQuery.of(context).size;
    final l10n = context.l10n;
    final items = elements.contains('All') ? elements : ['All', ...elements];
    return SizedBox(
      width: min(size.width * 0.50, 240),
      child: ReactiveDropdownField<String>(
        formControl: formControl,
        decoration: InputDecoration(
          labelText: labelText ?? l10n.selectAnOption,
          border: const OutlineInputBorder(),
        ),
        items: items
            .toSet()
            .map(
              (e) => DropdownMenuItem<String>(
                value: e,
                child: Text(e),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

Widget _reactiveDatePicker({
  required BuildContext context,
  required FormControl<DateTime> formControl,
  String? hintText,
  required void Function(FormControl control) onChanged,
}) {
  final size = MediaQuery.of(context).size;
  return SizedBox(
    width: min(size.width * 0.40, 240),
    child: ReactiveTextField<DateTime>(
      formControl: formControl,
      valueAccessor: CustomDateTimeValueAccessor(),
      readOnly: true,
      decoration: InputDecoration(
        labelText: hintText,
        prefixIcon: const Icon(Icons.date_range),
      ),
      onTap: (form) async {
        final selectedDate = await showDatePicker(
          context: context,
          initialDate: formControl.value,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (selectedDate == null || !context.mounted) return;
        final selectedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(DateTime.now()),
          builder: (BuildContext context, Widget? child) {
            if (MediaQuery.of(context).alwaysUse24HourFormat) {
              return child!;
            } else {
              return Localizations.override(
                context: context,
                locale: const Locale('en', 'US'),
                child: child,
              );
            }
          },
        );
        if (selectedTime == null) return;
        formControl.value = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        onChanged(formControl);
      },
    ),
  );
}

class CustomDateTimeValueAccessor
    extends ControlValueAccessor<DateTime, String> {
  @override
  String? modelToViewValue(DateTime? modelValue) {
    if (modelValue == null) return null;
    return DateFormat('dd MMM yyyy hh:mm a').format(modelValue);
  }

  @override
  DateTime? viewToModelValue(String? viewValue) {
    if (viewValue == null || viewValue.isEmpty) return null;
    return DateFormat('dd MMM yyyy hh:mm a').parseStrict(viewValue);
  }
}

class _DownloadAndSendEmail extends ConsumerStatefulWidget {
  const _DownloadAndSendEmail();

  @override
  ConsumerState<_DownloadAndSendEmail> createState() =>
      _DownloadAndSendEmailState();
}

class _DownloadAndSendEmailState extends ConsumerState<_DownloadAndSendEmail> {
  late FormGroup form;

  @override
  void initState() {
    form = FormGroup({
      'email': FormControl<String>(
        validators: [Validators.required, Validators.email],
      ),
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(getAllOrdersToExportProvider);
    ref.watch(exportOrderProvider);

    final l10n = context.l10n;
    return ReactiveForm(
      formGroup: form,
      child: Wrap(
        runSpacing: 16,
        spacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SubmitButton(
            onSubmitWithoutForm: () {
              ref.read(exportOrderProvider.notifier).export((results) {
                ref
                    .read(exportOrderProvider.notifier)
                    .createCsvAndDownload(results.data!);
              });
            },
            form: null,
            label: l10n.download,
            provider: exportOrderProvider,
          ),
          const SizedBox(
            width: 8,
          ),
          SubmitButton(
            onSubmitWithoutForm: () {
              ref.read(exportOrderProvider.notifier).export((orders) async {
                context.l10n;
                await generatePdf(orders, context.l10n);
              });
            },
            form: null,
            label: l10n.printPdf,
            provider: exportOrderProvider,
          ),
          SizedBox(
            width: 270,
            child: ReactiveTextField(
              formControl: form.control('email') as FormControl,
              decoration: InputDecoration(
                hintText: l10n.enterEmailToSendOrders,
              ),
              keyboardType: TextInputType.emailAddress,
              validationMessages: {
                ValidationMessage.email: (_) => l10n.validationMsgEmail,
              },
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'\s\b|\b\s')),
                FilteringTextInputFormatter.singleLineFormatter,
              ],
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          const _SendEmailButton(),
        ],
      ),
    );
  }

  Future<void> generatePdf(
    GetAllOrdersToExportResponseModel result,
    AppLocalizations l10n,
  ) async {
    final filter = ref.read(orderFilterPProvider);
    final auth = await ref.read(authControllerProvider.future);
    //move doc.addPage inisde layoutPrinting this resolve this issue: https://github.com/DavBfr/dart_pdf/issues/1586
    if (kDebugMode) {
      print('Before Layout PDF');
    }
    await Printing.layoutPdf(
      name: 'orders.pdf',
      usePrinterSettings: true,
      onLayout: (PdfPageFormat format) async {
        return buildPdfAsText(result, auth.merchantId, filter, format, l10n);
      },
    );
    if (kDebugMode) {
      print('After Layout PDF');
    }
  }

  Future<Uint8List> buildPdf(
    GetAllOrdersToExportResponseModel result,
    OrderFilterModel filter,
    PdfPageFormat format,
  ) async {
    final isSmall = format.availableWidth < 300;
    final margin = isSmall ? const pw.EdgeInsets.all(8) : null;
    final fontSize = isSmall ? 8.0 : 12.0;

    final orders = result.data!;
    final cantXPage = result.hasFilter ? 18 : 20;

    final doc = pw.Document();

    // Definir el ancho de cada columna en el PDF
    const columnWidths = {
      0: pw.FlexColumnWidth(),
      1: pw.FlexColumnWidth(),
      2: pw.FlexColumnWidth(),
      3: pw.FlexColumnWidth(),
      4: pw.FlexColumnWidth(),
      5: pw.FlexColumnWidth(),
    };

    // Dividir la lista de órdenes en grupos de hasta 30 elementos por página
    final List<List<ExportResponseModel>> pages = [];
    for (int i = 0; i < orders.length; i += cantXPage) {
      pages.add(
        orders.sublist(
          i,
          i + cantXPage > orders.length ? orders.length : i + cantXPage,
        ),
      );
    }

    for (final pageOrders in pages) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: format,
          margin: margin,
          build: (pw.Context context) => [
            if (result.hasFilter)
              pw.FittedBox(
                child: pw.TableHelper.fromTextArray(
                  context: context,
                  data: [
                    [
                      if (result.hasStartDate) 'From',
                      if (result.hasEndDate) 'To',
                      if (result.hasProductCategory) 'Product Category',
                      if (result.hasCashierName) 'Cashier',
                    ],
                    [
                      if (result.hasStartDate)
                        DateFormat('dd MMM yyyy hh:mm a')
                            .format(filter.startDate),
                      if (result.hasEndDate)
                        DateFormat('dd MMM yyyy hh:mm a')
                            .format(filter.endDate),
                      if (result.hasProductCategory) filter.productCategory,
                      if (result.hasCashierName) filter.cashierName,
                    ]
                  ],
                  cellStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: fontSize,
                  ),
                  headerStyle: pw.TextStyle(fontSize: fontSize),
                  columnWidths: columnWidths,
                ),
              ),
            pw.SizedBox(height: 8),
            pw.FittedBox(
              child: pw.TableHelper.fromTextArray(
                context: context,
                data: [
                  [
                    'Date Time',
                    'Order Number',
                    'Account Number',
                    'Product',
                    'Amount',
                    'Cashier',
                  ]
                ],
                cellStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: fontSize,
                ),
                headerStyle: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                columnWidths: columnWidths,
              ),
            ),
            for (final order in pageOrders)
              pw.FittedBox(
                child: pw.TableHelper.fromTextArray(
                  context: context,
                  data: [
                    [
                      order.dateTime,
                      order.orderNumber,
                      order.phoneNumber,
                      order.product,
                      order.amount,
                      order.cashier,
                    ]
                  ],
                  headerStyle: pw.TextStyle(fontSize: fontSize),
                  cellStyle: pw.TextStyle(fontSize: fontSize),
                  columnWidths: columnWidths,
                ),
              ),
          ],
        ),
      );
    }

    if (kDebugMode) {
      print('Saving pdf');
    }
    return doc.save();
  }
}

Future<Uint8List> buildPdfAsText(
  GetAllOrdersToExportResponseModel result,
  int mid,
  OrderFilterModel filter,
  PdfPageFormat format,
  AppLocalizations l10n,
) async {
  final isSmall = format.availableWidth < 300;
  final margin =
      isSmall ? const pw.EdgeInsets.all(8) : const pw.EdgeInsets.all(16);
  final fontSize = isSmall ? 8.0 : 12.0;

  final orders = result.data!.take(result.data!.length - 1);

  final doc = pw.Document();

  final dateFormat = DateFormat('dd MMM yyyy hh:mm a');

  final headerLines = <String>[
    '\n',
    'MID: $mid',
    '${dateFormat.format(filter.startDate)} - ${dateFormat.format(filter.endDate)}',
    '\n',
  ];

  final cashiers = orders.map((o) => o.cashier).where((c) => c != null).toSet();

  // total amount per cashier
  final cashierSummaries = cashiers.map((cashier) {
    final cashierOrders = orders.where((o) => o.cashier == cashier);
    final amount = cashierOrders
        .map((o) => double.tryParse(o.amount?.replaceAll('\$', '') ?? '0') ?? 0)
        .fold(0.0, (a, b) => a + b);
    final total = cashierOrders.length;
    final cashierName = cashier != null && cashier.isNotEmpty ? cashier : '-';
    return [
      '$cashierName ($total)',
      '${l10n.amount.toUpperCase()}: \$${amount.toStringAsFixed(2)}',
    ];
  }).toList();

  final summaryLines = <String>[
    '\n',
    for (final cashierSummary in cashierSummaries) ...[
      ...cashierSummary,
      '\n',
    ],
  ];

  final totalAmount = orders
      .map((o) => double.tryParse(o.amount?.replaceAll('\$', '') ?? '0') ?? 0)
      .fold(0.0, (a, b) => a + b);

  final lines = <String>[
    '\n',
    for (final order in orders) ...[
      '${l10n.product.toUpperCase()}: ${order.product}',
      if (order.phoneNumber != null &&
          (order.phoneNumber!.isNotEmpty || order.phoneNumber == '-'))
        '${l10n.account.toUpperCase()}: ${order.phoneNumber}',
      '${l10n.amount.toUpperCase()}: ${order.amount}',
      '${l10n.order.toUpperCase()}: ${order.orderNumber}',
      '${l10n.date.toUpperCase()}: ${order.dateTime}',
      if (order.refunded != null &&
          (order.refunded!.isNotEmpty || order.refunded != '-'))
        '${l10n.refund.toUpperCase()}: ${order.refunded}',
      '${l10n.cashier.toUpperCase()}: ${order.cashier}',
      '\n',
    ],
    '${l10n.total.toUpperCase()}: \$${totalAmount.toStringAsFixed(2)}',
    '\n',
  ];

  doc.addPage(
    pw.MultiPage(
      margin: margin,
      pageFormat: format,
      build: (pw.Context context) {
        return [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                l10n.ordersReport.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              for (final line in headerLines)
                pw.Text(
                  line,
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              pw.Text(
                l10n.orders.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              for (final line in lines)
                pw.Text(
                  line,
                  style: pw.TextStyle(fontSize: fontSize),
                ),
              pw.Text(
                l10n.summaryPerCashier.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: fontSize,
                  fontWeight: pw.FontWeight.bold,
                ),
                textAlign: pw.TextAlign.center,
              ),
              for (final line in summaryLines)
                pw.Text(
                  line,
                  style: pw.TextStyle(fontSize: fontSize),
                ),
            ],
          ),
        ];
      },
    ),
  ); // Page

  return doc.save();
}

class _SendEmailButton extends ConsumerWidget {
  const _SendEmailButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    return SubmitButton(
      onSubmit: (map) {
        final email = (form.value! as Map)['email'] as String;
        ref.read(sendEmailOrderProvider.notifier).sendEmail(
          email,
          onSuccess: () {
            ToastPrepaid.showSuccess(
              context,
              message: l10n.emailSentSuccessfully,
            );
            form.reset();
          },
          onError: () {
            ToastPrepaid.showFailed(
              context,
              message: l10n.emailSentError,
            );
            form.reset();
          },
        );
      },
      form: form,
      provider: sendEmailOrderProvider,
      label: l10n.send,
    );
  }
}

class _TableOrders extends ConsumerWidget {
  const _TableOrders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = getallordersProvider();
    final orders = ref.watch(provider);
    final l10n = context.l10n;

    return orders.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: orders.isRefreshing,
        provider: provider,
      ),
      loading: () => const LoadingTableWidget(),
      data: (data) {
        // final ordersList = data.data!
        //   ..sort(
        //     (a, b) => (a.cashierName ?? '').compareTo(b.operatorName ?? ''),
        //   );
        final rows = _toListPLutoRow(data.data!);
        final columns = [
          MyPlutoColumn(
            title: l10n.date,
            field: 'a',
            enableSorting: true,
            type: PlutoColumnType.date(format: 'M/d/yy hh:mm a'),
            sort: PlutoColumnSort.descending,
          ),
          MyPlutoColumn(
            title: l10n.orderNumber,
            field: 'b',
            enableSorting: true,
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.accountNumber,
            field: 'c',
            enableSorting: true,
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.product,
            field: 'd',
            enableSorting: true,
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.cashierName,
            field: 'e',
            enableSorting: true,
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.amount,
            field: 'f',
            enableSorting: true,
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: '',
            field: 'j',
            type: PlutoColumnType.text(),
            renderer: (rendererContext) {
              final order = rendererContext.cell.value as OrderModel;
              final refundProvider = refundOrderProvider(order.id!);
              final refund = ref.watch(refundProvider);
              // final refund  = ref.watch(provider)
              return Row(
                children: [
                  if (!refund && (order.isRefundable ?? false))
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: !refund && (order.isRefundable ?? false)
                          ? () {
                              showBinaryDialog(
                                context,
                                title: l10n.refund,
                                text: l10n.areYouSureToRefund,
                                actionText: l10n.accept,
                                onAction: () {
                                  ref.read(refundProvider.notifier).refund(
                                        order.id!,
                                        onSuccess: () {
                                          ref.invalidate(provider);
                                          ToastPrepaid.showSuccess(
                                            context,
                                            message: l10n.refundSuccessfuly,
                                          );
                                        },
                                        onError: () => ToastPrepaid.showFailed(
                                          context,
                                          message: l10n.refundError,
                                        ),
                                      );
                                },
                              );
                            }
                          : null,
                      child: Text(l10n.refund),
                    ),
                  Flexible(
                    child: IconButton(
                      color: Colors.green,
                      tooltip: l10n.viewReceipt,
                      onPressed: order.isResendable ?? false
                          ? () {
                              showDialog(
                                context: context,
                                builder: (context) => ResendDialog(
                                  orderId: order.id!,
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.receipt_long_rounded),
                    ),
                  ),
                  // Expanded(
                  //   child: FilledButton(
                  //     style: ButtonStyle(
                  //       foregroundColor:
                  //           const MaterialStatePropertyAll(Colors.white),
                  //       backgroundColor:
                  //           MaterialStateProperty.resolveWith<Color>(
                  //         (states) {
                  //           if (states.contains(MaterialState.disabled)) {
                  //             return Colors
                  //                 .grey; // Color cuando está deshabilitado
                  //           }
                  //           return Colors.red; // Color en otros estados
                  //         },
                  //       ),
                  //     ),
                  //     onPressed: order.isRefundable ?? false
                  //         ? () {
                  //             ref
                  //                 .read(refundOrderProvider.notifier)
                  //                 .refund(order.id!, () {
                  //               ref.invalidate(provider);
                  //             });
                  //           }
                  //         : null,
                  //     child: const AutoSizeText(
                  //       'Refund',
                  //       minFontSize: 10,
                  //       maxLines: 1,
                  //     ),
                  //   ),
                  // ),
                  // const SizedBox(
                  //   width: 8,
                  // ),
                  // Expanded(
                  //   child: FilledButton(
                  //     style: ButtonStyle(
                  //       foregroundColor:
                  //           const MaterialStatePropertyAll(Colors.white),
                  //       backgroundColor:
                  //           MaterialStateProperty.resolveWith<Color>(
                  //         (states) {
                  //           if (states.contains(MaterialState.disabled)) {
                  //             return Colors
                  //                 .grey; // Color cuando está deshabilitado
                  //           }
                  //           return Colors.green; // Color en otros estados
                  //         },
                  //       ),
                  //     ),
                  //     onPressed: order.isResendable ?? false
                  //         ? () {
                  //             showDialog(
                  //               context: context,
                  //               builder: (context) => ResendDialog(
                  //                 orderId: order.id!,
                  //               ),
                  //             );
                  //           }
                  //         : null,
                  //     child: AutoSizeText(
                  //       l10n.receipt,
                  //       maxLines: 1,
                  //       minFontSize: 10,
                  //     ),
                  //   ),
                  // ),
                ],
              );
            },
          ),
        ];
        return TableWidget(
          columns: columns,
          createHeader: (p0) => const _HeaderTableWidget(),
          createFooter: (stateManager) {
            return PlutoLazyPagination(
              fetchWithSorting: false,
              fetchWithFiltering: false,
              fetch: (plpr) => fetch(request: plpr, ref: ref, data: data),
              stateManager: stateManager,
            );
          },
          rows: rows,
        );
      },
    );
  }

  List<PlutoRow> _toListPLutoRow(List<OrderModel> ordersList) {
    return ordersList
        .map(
          (e) => PlutoRow(
            type: PlutoRowType.normal(),
            cells: {
              'a': PlutoCell(value: e.timeStamp),
              'b': PlutoCell(value: e.id ?? ''),
              'c': PlutoCell(value: e.phoneNumber ?? ''),
              'd': PlutoCell(value: e.productName ?? ''),
              'e': PlutoCell(value: e.operatorName ?? ''),
              'f': PlutoCell(value: _currency(e.amount)),
              'j': PlutoCell(value: e),
            },
          ),
        )
        .toList();
  }

  Future<PlutoLazyPaginationResponse> fetch({
    required PlutoLazyPaginationRequest request,
    required GetAllOrdersResponseModel data,
    required WidgetRef ref,
  }) async {
    final page = request.page;
    final result = page == 1
        ? await Future.value(data)
        : (await ref.read(getallordersProvider(page: page).future));

    final totalPages = ((result.count ?? 0) / 10).ceil();
    return Future.value(
      PlutoLazyPaginationResponse(
        totalPage: totalPages,
        rows: _toListPLutoRow(result.data!),
      ),
    );
  }

  String _currency(double? value) {
    if (value == null) return '';
    return '\$${value.toStringAsFixed(2)}';
  }
}

class _HeaderTableWidget extends ConsumerWidget {
  const _HeaderTableWidget();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderSummary = ref.watch(getallorderssummaryProvider).asData?.value;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _rowText(
            title: l10n.transactions,
            subtitle: orderSummary?.transactions.toString(),
          ),
          _rowText(
            title: l10n.totalSales,
            subtitle: orderSummary?.totalSales,
          ),
          _rowText(title: l10n.refunds, subtitle: orderSummary?.refunds),
        ],
      ),
    );
  }

  Widget _rowText({required String title, required String? subtitle}) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Text('$title: '),
          const SizedBox(
            width: 4,
          ),
          if (subtitle == null)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: AspectRatio(
                aspectRatio: 1,
                child: CircularProgressIndicator(),
              ),
            )
          else
            Text(subtitle),
        ],
      ),
    );
  }
}
