
import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pluto_grid_plus/pluto_grid_plus.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/widgets/service_error_widget.dart';
import 'package:prepaid/src/common/widgets/submit_button.dart';
import 'package:prepaid/src/common/widgets/table_widget.dart';
import 'package:prepaid/src/features/administration/cashier/application/cashier_service.dart';
import 'package:prepaid/src/features/administration/cashier/presentation/show_binary_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class CashierPage extends ConsumerStatefulWidget {
  const CashierPage({super.key});

  @override
  ConsumerState<CashierPage> createState() => _CashierPageState();
}

class _CashierPageState extends ConsumerState<CashierPage>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = context.l10n;
    final showEdit = ValueNotifier<CashierModel?>(null);
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueListenableBuilder(
              valueListenable: showEdit,
              builder: (_, value, __) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value == null ? l10n.addCashier : l10n.editCashier,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  CashierCrud(
                    cashier: showEdit,
                    other: value == null
                        ? null
                        : FilledButton(
                            style: const ButtonStyle(
                              backgroundColor:
                                  MaterialStatePropertyAll(Colors.red),
                            ),
                            onPressed: () {
                              showEdit.value = null;
                            },
                            child: Text(l10n.cancel),
                          ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                ],
              ),
            ),
            Text(l10n.cashiers),
            const SizedBox(
              height: 8,
            ),
            Expanded(
              child: CashierTable(
                onEdit: (cashier) => showEdit.value = cashier,
                onDelete: () {
                  ref.invalidate(getallcashiersProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

class CashierCrud extends StatefulWidget {
  const CashierCrud({
    super.key,
    required this.cashier,
    this.other,
  });

  final ValueNotifier<CashierModel?> cashier;
  final Widget? other;

  @override
  State<CashierCrud> createState() => _CashierCrudState();
}

class _CashierCrudState extends State<CashierCrud> {
  late FormGroup form;

  @override
  void initState() {
    form = FormGroup({
      'Name': FormControl(
        validators: [Validators.required],
      ),
      'UserName': FormControl(
        validators: [Validators.required],
      ),
      'Password': FormControl(
        validators: [Validators.required],
      ),
      'Id': FormControl(),
      'MerchantId': FormControl(),
      'MerchantPassword': FormControl(),
      'SystemType': FormControl(),
    });

    widget.cashier.addListener(() {
      form.updateValue({
        'Id': widget.cashier.value?.id,
        'Name': widget.cashier.value?.name,
        'UserName': widget.cashier.value?.userName,
        'Password': widget.cashier.value?.password,
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    widget.cashier.dispose();
    super.dispose();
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
          _reactiveText(
            context: context,
            formControl: form.control('Name') as FormControl,
            hintText: l10n.name,
            prefixIcon: Icons.person,
          ),
          _reactiveText(
            context: context,
            formControl: form.control('UserName') as FormControl,
            hintText: l10n.username,
            prefixIcon: Icons.person_2_outlined,
          ),
          _reactiveText(
            context: context,
            formControl: form.control('Password') as FormControl,
            hintText: l10n.password,
            prefixIcon: Icons.lock,
            obscureText: true,
          ),
          SubmitButtonCreate(
            isCreate: widget.cashier.value == null,
            onSuccess: () {
              widget.cashier.value = null;
            },
          ),
          if (widget.other != null) widget.other!,
        ],
      ),
    );
  }

  Widget _reactiveText<T>({
    required BuildContext context,
    required IconData prefixIcon,
    String? formControlName,
    FormControl<T>? formControl,
    String? hintText,
    bool obscureText = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final l10n = context.l10n;
    return SizedBox(
      width: 200,
      child: ReactiveTextField<T>(
        formControl: formControl,
        formControlName: formControlName,
        decoration: InputDecoration(
          prefixIcon: Icon(prefixIcon),
          hintText: hintText,
        ),
        keyboardType: keyboardType,
        obscureText: obscureText,
        validationMessages: {
          ValidationMessage.required: (_) => l10n.validationMsgRequired,
        },
        inputFormatters: inputFormatters,
      ),
    );
  }
}

class SubmitButtonCreate extends ConsumerWidget {
  const SubmitButtonCreate({
    super.key,
    required this.isCreate,
    required this.onSuccess,
  });

  final bool isCreate;
  final void Function() onSuccess;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    return SubmitButton(
      onSubmit: (map) {
        final model = AddCashierModel.fromJson(map);
        ref.read(cashierCrudProvider.notifier).createOrUpdate(
          model,
          isCreate,
          () {
            form.reset();
            ref.invalidate(getallcashiersProvider);
            onSuccess.call();
          },
        );
      },
      label: isCreate ? l10n.create : l10n.updateCashier,
      provider: cashierCrudProvider,
      form: form,
    );
  }
}

class CashierTable extends ConsumerWidget {
  const CashierTable({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });
  final void Function(CashierModel) onEdit;
  final void Function() onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cashierAsync = ref.watch(getallcashiersProvider);
    return cashierAsync.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      error: (error, stackTrace) => ServiceErrorWidget(
        error: error.toString(),
        isRefreshing: cashierAsync.isRefreshing,
        provider: getallcashiersProvider,
      ),
      loading: () => const LoadingTableWidget(),
      data: (cashiers) {
        final rows = cashiers
            .map(
              (e) => PlutoRow(
                cells: {
                  'a': PlutoCell(value: e.name),
                  'b': PlutoCell(value: e.userName),
                  'c': PlutoCell(value: e.password),
                  'd': PlutoCell(value: e.timeStamp),
                  'e': PlutoCell(value: e),
                },
              ),
            )
            .toList();
        final columns = [
          MyPlutoColumn(
            title: l10n.name,
            field: 'a',
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.username,
            field: 'b',
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.password,
            field: 'c',
            type: PlutoColumnType.text(),
          ),
          MyPlutoColumn(
            title: l10n.dateCreated,
            field: 'd',
            type: PlutoColumnType.date(format: 'MMM d, y'),
          ),
          MyPlutoColumn(
            title: '',
            field: 'e',
            type: PlutoColumnType.text(),
            width: 100,
            renderer: (rendererContext) {
              final cashier = rendererContext.cell.value as CashierModel;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Flexible(
                    child: IconButton(
                      tooltip: l10n.edit,
                      color: Colors.blue,
                      onPressed: () {
                        onEdit.call(cashier);
                      },
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ),
                  Flexible(
                    child: IconButton(
                      tooltip: l10n.delete,
                      color: Colors.red,
                      onPressed: () {
                        showBinaryDialog(
                          context,
                          title: l10n.atention,
                          text: l10n.areYouSureYouWantToDeleteThisCashier,
                          actionText: l10n.accept,
                          onAction: () {
                            ref
                                .read(cashierCrudProvider.notifier)
                                .delete(cashier.id, () {
                              onDelete.call();
                            });
                          },
                        );
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                ],
              );
            },
          ),
        ];
        return TableWidget(
          columns: columns,
          rows: rows,
        );
      },
    );
  }
}
