import 'package:animated_toast_list/animated_toast_list.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prepaid/l10n/l10n.dart';
import 'package:prepaid/src/common/configuration/configuration.dart';
import 'package:prepaid/src/common/forms/validators/validators.dart';
import 'package:prepaid/src/common/models/user_preferences.dart';
import 'package:prepaid/src/common/routing/router.dart';
import 'package:prepaid/src/common/theming/theme.dart';
import 'package:prepaid/src/common/toast/toast_app.dart';
import 'package:prepaid/src/common/widgets/unfocus.dart';
import 'package:prepaid/src/features/settings/services/preferences_provider.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';
import 'package:reactive_phone_form_field/reactive_phone_form_field.dart';

class App extends ConsumerWidget {
  const App({super.key});

  static final toastKey = GlobalKey<State>();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuration = ref.watch(getConfigurationProvider);
    final router = ref.watch(routerProvider);
    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);
    final preferences = ref.watch(preferencesControllerProvider).value;
    final preferencesTheme = preferences?.themeMode ?? -1;
    ref.listen(preferencesControllerProvider, (_, next) {
      if (next.hasValue && next.value!.themeMode == -1) {
        final brightness = MediaQuery.of(context).platformBrightness;
        final themeValue = brightness == Brightness.dark ? 2 : 1;
        ref
            .read(preferencesControllerProvider.notifier)
            .setMode(ThemeMode.values[themeValue]);
      }
    });

    return Unfocus(
      child: ToastListOverlay<ToastPrepaidModel>(
        position: configuration.toastListOverlayPosition,
        itemBuilder: (
          BuildContext context,
          ToastPrepaidModel item,
          int index,
          Animation<double> animation,
        ) =>
            ToastPrepaid.buildToast(
          App.toastKey.currentContext!,
          item,
          index,
          animation,
        ),
        child: MaterialApp.router(
          key: toastKey,
          title: 'Blackstone POS',
          localizationsDelegates: AppLocalizations.localizationsDelegates +
              PhoneFieldLocalization.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales +
              PhoneFieldLocalization.supportedLocales,
          locale: preferences.locale,
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: preferencesTheme == -1
              ? ThemeMode.light
              : ThemeMode.values[preferences!.themeMode],
          routerConfig: router,
          // ignore: deprecated_member_use
          useInheritedMediaQuery: true,

          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);
            final l10n = context.l10n;

            return DevicePreview.appBuilder(
              context,
              ReactiveFormConfig(
                validationMessages: getDefaultValidationMessages(l10n),
                child: MediaQuery(
                  data: mediaQuery.copyWith(
                    textScaler: TextScaler.linear(preferences?.textScale ?? 1),
                  ),
                  child: child!,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
