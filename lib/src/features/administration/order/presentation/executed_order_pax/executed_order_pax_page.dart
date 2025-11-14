import 'dart:math';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/extensions/commons_extensions.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:prepaid/src/common/models/order_model.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/infinite_scroll/paged_list_view_bpbase_widget.dart';
import 'package:prepaid/src/common/widgets/status/provider_status.dart';
import 'package:prepaid/src/common/widgets/table/element_widget.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/show_binary_dialog.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:prepaid/src/features/administration/order/presentation/widgets/order_detail_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class ExecutedOrderPaxPage extends ConsumerStatefulWidget {
  const ExecutedOrderPaxPage({super.key});

  @override
  ConsumerState<ExecutedOrderPaxPage> createState() =>
      _ExecutedOrderPaxPageState();
}

class _ExecutedOrderPaxPageState extends ConsumerState<ExecutedOrderPaxPage>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    return Scaffold(
      body: ProviderStatus(
        provider: getallordersProvider(),
        header: (_) => Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: const _OrderFilter(),
        ),
        data: (data) => PagedListViewBPBaseWidget(
          fetch: (p0) => ref.read(getallordersProvider(page: p0).future),
          firstElements: data,
          itemBuilder: (_, e, __, ___) {
            final refundProvider = refundOrderProvider(e.id!);
            final refund = ref.watch(refundProvider);

            return Stack(
              children: [
                ElementWidget(
                  title:
                      'Order #: ${e.id}${e.amount != null ? " - \$${e.amount!.toStringAsFixed(2)}" : ""}',
                  subtitle1: e.timeStamp?.formattedDateHour(l10n),
                  details: () => showOrderDetailDialog(
                    context: context,
                    order: e,
                  ),
                ),
                if (!refund && (e.isRefundable ?? false))
                  Positioned(
                    right: 40,
                    top: 5,
                    child: _buildRefundButton(
                      context,
                      l10n,
                      ref,
                      e,
                    ),
                  )
                else
                  const SizedBox(),
              ],
            );
          },
        ),
      ),
    );
  }

  IconButton _buildRefundButton(
    BuildContext context,
    AppLocalizations l10n,
    WidgetRef ref,
    OrderModel e,
  ) {
    final refundProvider = refundOrderProvider(e.id!);

    return IconButton.filled(
      onPressed: () {
        showBinaryDialog(
          context,
          title: l10n.refund,
          text: l10n.areYouSureToRefund,
          actionText: l10n.accept,
          onAction: () {
            ref.read(refundProvider.notifier).refund(
                  e.id!,
                  onSuccess: () {
                    ref.invalidate(getallordersProvider);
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
      },
      icon: const Icon(Icons.refresh),
      color: Colors.green,
    );
  }

  @override
  // TODO: implement wantKeepAlive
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
        ],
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
