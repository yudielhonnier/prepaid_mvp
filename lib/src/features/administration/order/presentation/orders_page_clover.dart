import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/extensions/commons_extensions.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:prepaid/src/common/models/order_model.dart';
import 'package:prepaid/src/common/widgets/infinite_scroll/paged_list_view_bpbase_widget.dart';
import 'package:prepaid/src/common/widgets/status/provider_status.dart';
import 'package:prepaid/src/common/widgets/table/element_widget.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/widgets/order_detail_dialog.dart';
import 'package:prepaid/src/features/main_products/application/main_products_service.dart';
import 'package:prepaid/src/features/settings/services/preferences_provider.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class OrdersPageClover extends ConsumerStatefulWidget {
  const OrdersPageClover({super.key});

  @override
  ConsumerState<OrdersPageClover> createState() => _OrdersPageWebState();
}

class _OrdersPageWebState extends ConsumerState<OrdersPageClover>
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
            Expanded(
              child: _ListViewOrders(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class _ListViewOrders extends ConsumerWidget {
  const _ListViewOrders();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return ProviderStatus(
      provider: getallordersProvider(),
      header: (_) => const SizedBox(),
      data: (data) => PagedListViewBPBaseWidget(
        fetch: (p0) => ref.read(getallordersProvider(page: p0).future),
        firstElements: data,
        itemBuilder: (_, e, __, ___) {
          final refundProvider = refundOrderProvider(e.id!);
          ref.watch(refundProvider);

          return ElementWidget(
            title:
                'Order #: ${e.id}${e.amount != null ? " - \$${e.amount!.toStringAsFixed(2)}" : ""}',
            subtitle1: e.timeStamp?.formattedDateHour(l10n),
            details: () => showOrderDetailDialog(
              context: context,
              order: e,
            ),
          );
        },
      ),
    );
  }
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
    final size = MediaQuery.of(context).size;

    return ReactiveForm(
      formGroup: form,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            ],
          ),
          Row(
            children: [
              _todaySubmitButtons(size, l10n),
              const Spacer(),
              _reactiveDropDown(
                context: context,
                elements:
                    ref.watch(mainProductsServiceProvider).asData?.value.data ??
                        [],
                labelText: l10n.productCategory,
                formControl:
                    form.control('productCategory') as FormControl<String>,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _todaySubmitButtons(Size size, AppLocalizations l10n) {
    final preferences = ref.watch(preferencesControllerProvider).value;
    final textScale = preferences?.textScale;

    return Container(
      padding: const EdgeInsets.only(top: 4),
      width: min(size.width * 0.45, 240),
      child: Row(
        children: [
          FilledButton(
            style: ButtonStyle(
              shape: MaterialStatePropertyAll(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              padding: MaterialStatePropertyAll(
                EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: textScale! > 1.0 ? 12 : 14,
                ),
              ),
              backgroundColor: const MaterialStatePropertyAll(Colors.white),
              foregroundColor: const MaterialStatePropertyAll(Colors.blue),
            ),
            onPressed: () {
              ref.read(orderFilterPProvider.notifier).today();
            },
            child: Text(l10n.today),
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
    return Container(
      width: min(size.width * 0.45, 240),
      padding: const EdgeInsets.only(top: 4),
      child: ReactiveDropdownField<String>(
        iconSize: 20,
        formControl: formControl,
        decoration: InputDecoration(
          labelText: labelText ?? l10n.selectAnOption,
          border: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        items: items
            .toSet()
            .map(
              (e) => DropdownMenuItem<String>(value: e, child: Text(e)),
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
    width: min(size.width * 0.45, 240),
    child: ReactiveTextField<DateTime>(
      formControl: formControl,
      valueAccessor: CoverDateTimeValueAccessor(),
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

class CoverDateTimeValueAccessor
    extends ControlValueAccessor<DateTime, String> {
  @override
  String? modelToViewValue(DateTime? modelValue) {
    if (modelValue == null) return null;
    return DateFormat('dd MMM yyyy').format(modelValue);
  }

  @override
  DateTime? viewToModelValue(String? viewValue) {
    if (viewValue == null || viewValue.isEmpty) return null;
    return DateFormat('dd MMM yyyy hh:mm a').parseStrict(viewValue);
  }
}
