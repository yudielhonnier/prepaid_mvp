import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/pdf/order_pdf_service.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/utils/privacy_util.dart';
import 'package:prepaid/src/common/widgets/dialogs/markdown_dialogs.dart';
import 'package:prepaid/src/common/widgets/submit_button.dart';
import 'package:prepaid/src/features/administration/order/application/order_service.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class SendSmsEmail extends ConsumerWidget {
  const SendSmsEmail({
    super.key,
    required this.orderId,
    this.order,
    this.receipt,
  });
  final int orderId;
  final String? receipt;
  final OrderModel? order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 240,
      child: Padding(
        padding: const EdgeInsets.all(
          16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // _Phone(orderId),
            _Email(orderId),
            if (order != null) ...[
              const SizedBox(
                height: 16,
              ),
              if (receipt != null)
                PrintTicketButton(
                  receipt: receipt!,
                ),
              // _PrintOrder(order: order!),
            ],
          ],
        ),
      ),
    );
  }
}

class PrintTicketButton extends ConsumerWidget {
  const PrintTicketButton({
    required this.receipt,
  });
  final String receipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return FilledButton(
      onPressed: () async {
        await OrderPDFService.printReceipt(receipt);
      },
      child: Text(l10n.print),
    );
  }
}

class PrintOrderButton extends ConsumerWidget {
  const PrintOrderButton({
    required this.order,
  });
  final OrderModel order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return FilledButton(
      onPressed: () async {
        await OrderPDFService.printOrder(order.toJson());
      },
      child: Text(l10n.print),
    );
  }
}

class _Phone extends ConsumerStatefulWidget {
  const _Phone(this.orderId);
  final int orderId;

  @override
  ConsumerState<_Phone> createState() => _PhoneState();
}

class _PhoneState extends ConsumerState<_Phone> {
  late final FormGroup form = FormGroup({
    'phone': FormControl<String>(
      validators: [
        Validators.required,
      ],
    ),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReactiveForm(
      formGroup: form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReactiveTextField<String>(
            formControl: form.control('phone') as FormControl<String>,
            decoration: InputDecoration(
              hintText: l10n.enterPhoneRecipient,
            ),
            keyboardType: TextInputType.number,
            validationMessages: {
              ValidationMessage.required: (_) => l10n.validationMsgRequired,
            },
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: _Terms(),
          ),
          _SubmitButtonPhone(
            orderId: widget.orderId,
            onSuccess: () {},
          ),
        ],
      ),
    );
  }
}

class _SubmitButtonPhone extends ConsumerWidget {
  const _SubmitButtonPhone({
    required this.onSuccess,
    required this.orderId,
  });
  final void Function() onSuccess;
  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    return Row(
      children: [
        Expanded(
          child: SubmitButton(
            onSubmit: (map) {
              final phone = map['phone']! as String;
              ref.read(resendOrderProvider(0).notifier).sendAsSms(
                phone,
                orderId,
                () {
                  form.reset();
                  onSuccess.call();
                },
              );
            },
            other: ref.watch(termsControllerProvider),
            // label: l10n.sendAsSms,
            label: l10n.sendSms,
            provider: resendOrderProvider(0),
            form: form,
          ),
        ),
      ],
    );
  }
}

class _Email extends ConsumerStatefulWidget {
  const _Email(this.orderId);
  final int orderId;

  @override
  ConsumerState<_Email> createState() => _EmailState();
}

class _EmailState extends ConsumerState<_Email> {
  late FormGroup form;

  @override
  void initState() {
    form = FormGroup({
      'email': FormControl<String>(
        validators: [
          Validators.required,
          Validators.email,
        ],
      ),
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReactiveForm(
      formGroup: form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReactiveTextField<String>(
            formControl: form.control('email') as FormControl<String>,
            decoration: InputDecoration(
              hintText: l10n.enterEmailRecipient,
            ),
            keyboardType: TextInputType.emailAddress,
            validationMessages: {
              ValidationMessage.required: (_) => l10n.validationMsgRequired,
              ValidationMessage.email: (_) => l10n.validationMsgEmail,
            },
            inputFormatters: [
              FilteringTextInputFormatter.singleLineFormatter,
              FilteringTextInputFormatter.deny(RegExp(r'\s')),
            ],
          ),
          const SizedBox(
            height: 16,
          ),
          _SubmitButtonEmail(
            orderId: widget.orderId,
            onSuccess: () {
              ToastPrepaid.showSuccess(
                context,
                message: l10n.emailSentSuccessfully,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SubmitButtonEmail extends ConsumerWidget {
  const _SubmitButtonEmail({
    required this.onSuccess,
    required this.orderId,
  });
  final void Function() onSuccess;
  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    return Row(
      children: [
        Expanded(
          child: SubmitButton(
            onSubmit: (map) {
              final phone = map['email']! as String;
              ref.read(resendOrderProvider(1).notifier).sendAsEmail(
                phone,
                orderId,
                () {
                  form.reset();
                  onSuccess.call();
                },
              );
            },
            other: ref.watch(termsControllerProvider),
            label: l10n.sendAsEmail,
            provider: resendOrderProvider(1),
            form: form,
          ),
        ),
      ],
    );
  }
}

class _Terms extends ConsumerWidget {
  const _Terms();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // final privacy = ref.watch(privacyProvider).value ?? 'loading privacy';
    // final termsOfUse = ref.watch(termsOfUseProvider).value ?? 'loading terms';

    return CheckboxListTile(
      value: ref.watch(termsControllerProvider),
      onChanged: (_) {
        ref.read(termsControllerProvider.notifier).toggle();
      },
      controlAffinity: ListTileControlAffinity.leading,
      title: Text.rich(
        TextSpan(
          text: l10n.acceptTermsOfUseAndPolicy,
          children: <TextSpan>[
            TextSpan(
              text: l10n.termOfUse,
              style: const TextStyle(
                decoration: TextDecoration.underline,
                color: Colors.blue,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  await showMarkDownDialog(
                    context,
                    data: termsofUseRaw,
                  );
                },
            ),
            TextSpan(
              text: l10n.and,
            ),
            TextSpan(
              text: l10n.privacyPolicy,
              style: const TextStyle(
                decoration: TextDecoration.underline,
                color: Colors.blue,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  await showMarkDownDialog(
                    context,
                    data: privacyRaw,
                  );
                },
            ),
            // can add more TextSpans here...
          ],
        ),
      ),
    );
  }
}

Future<void> showSendEmailDialog(
  BuildContext context, {
  required int orderId,
  OrderModel? order,
  String? receipt,
}) {
  return showDialog(
    context: context,
    builder: (context) {
      return Center(
        child: Material(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          child: SizedBox(
            height: 150,
            width: 300,
            child: SendSmsEmail(
              orderId: orderId,
              order: order,
              receipt: receipt,
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showSendSMSAndTermsDialog(
  BuildContext context, {
  required int orderId,
  OrderModel? order,
  String? receipt,
}) {
  return showDialog(
    context: context,
    builder: (context) {
      return Center(
        child: Material(
          borderRadius: const BorderRadius.all(Radius.circular(8)),
          child: SizedBox(
            width: 300,
            child: Padding(
              padding: const EdgeInsets.all(
                16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Phone(orderId),
                  if (order != null) ...[
                    const SizedBox(
                      height: 16,
                    ),
                    if (receipt != null)
                      PrintTicketButton(
                        receipt: receipt,
                      ),
                    // _PrintOrder(order: order!),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
