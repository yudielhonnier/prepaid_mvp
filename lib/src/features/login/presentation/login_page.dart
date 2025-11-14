import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/routing/routes.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/logo_dark_svg.dart';
import 'package:prepaid/src/common/widgets/logo_light_svg.dart';
import 'package:prepaid/src/features/auth/presentation/controllers/auth_controller.dart';
import 'package:prepaid/src/features/support/support_dialog.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:responsive_builder/responsive_builder.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final form = FormGroup({
    'MerchantId': FormControl<String>(validators: [Validators.required]),
    'MerchantPassword': FormControl<String>(validators: [Validators.required]),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final formWidget = ReactiveForm(
      formGroup: form,
      child: AutofillGroup(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox.square(
                dimension: 120,
                child: isDarkMode ? const LogoDarkSvg() : const LogoLightSvg(),
              ),
              const SizedBox(
                height: 32,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.loginUsernameFieldLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  ReactiveTextField(
                    formControlName: 'MerchantId',
                    autofillHints: const [AutofillHints.username],
                    validationMessages: {
                      ValidationMessage.required: (_) =>
                          l10n.validationMsgRequired,
                    },
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.text,
                  ),
                ],
              ),
              const SizedBox(
                height: 16,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.password,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Consumer(
                    builder: (context, ref, child) {
                      var obscureText = true;
                      return StatefulBuilder(
                        builder: (context, setState) {
                          return ReactiveTextField(
                            formControlName: 'MerchantPassword',
                            obscureText: obscureText,
                            autofillHints: const [AutofillHints.password],
                            validationMessages: {
                              ValidationMessage.required: (_) =>
                                  l10n.validationMsgRequired,
                            },
                            textInputAction: TextInputAction.done,
                            onEditingComplete: (control) {
                              ref
                                  .read(
                                    authControllerProvider.notifier,
                                  )
                                  .login(
                                    merchantId:
                                        form.value['MerchantId']! as String,
                                    password: form.value['MerchantPassword']!
                                        as String,
                                  );

                              // hide keyboard
                              FocusScope.of(context).unfocus();
                            },
                            decoration: InputDecoration(
                              suffixIcon: IconButton(
                                icon: obscureText
                                    ? const Icon(Icons.visibility)
                                    : const Icon(
                                        Icons.visibility_off,
                                      ),
                                onPressed: () {
                                  setState(() {
                                    obscureText = !obscureText;
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  TextButton(
                    onPressed: () {
                      showSupportDialog(context);
                    },
                    child: const Text(
                      'Forgot password? Contact support.',
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 32,
              ),
              const SubmitButtonLogin(),
            ],
          ),
        ),
      ),
    );
    return ResponsiveBuilder(
      builder: (context, sizingInformation) {
        if (sizingInformation.deviceScreenType == DeviceScreenType.mobile) {
          return Scaffold(
            body: Center(
              child: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Builder(
                    builder: (context) {
                      return formWidget;
                    },
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          body: Center(
            child: Card(
              shadowColor: Colors.black26,
              child: SizedBox(
                width: 400,
                child: Builder(
                  builder: (context) {
                    return formWidget;
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SubmitButtonLogin extends ConsumerWidget {
  const SubmitButtonLogin({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final form = ReactiveForm.of(context)!;
    final map = form.value! as Map<String, dynamic>;
    final authState = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      if (!next.isLoading && next.hasValue && !next.value!.isUnauthenticated) {
        const HomeRoute().go(context);
      }
      if (next.hasError && !next.isLoading) {
        ToastPrepaid.showFailed(context, message: next.error!.toString());
      }
    });
    return FilledButton(
      onPressed: form.invalid || authState.isLoading
          ? null
          : () async {
              return ref
                  .read(
                    authControllerProvider.notifier,
                  )
                  .login(
                    merchantId: map['MerchantId']! as String,
                    password: map['MerchantPassword'] as String,
                  );
            },
      child: authState.isLoading
          ? const CircularProgressIndicator()
          : Text(l10n.login),
    );
  }
}
