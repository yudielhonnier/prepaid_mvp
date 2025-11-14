import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme.g.dart';

@riverpod
ThemeData lightTheme(LightThemeRef ref) {
  return theme(
    ColorScheme.fromSeed(
      seedColor: Colors.blue,
    ),
  );
}

@riverpod
ThemeData darkTheme(DarkThemeRef ref) {
  return theme(
    ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
  );
}

ThemeData theme(ColorScheme colorSheme) {
  final theme = ThemeData(
    useMaterial3: true,
    colorScheme: colorSheme,
  );
  const toastStyle = ToastStyle();

  return theme.copyWith(
    colorScheme: colorSheme,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    extensions: {
      toastStyle,
    },
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorSheme.surfaceVariant.withAlpha(80),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colorSheme.surfaceVariant),
      ),
      focusColor: colorSheme.primaryContainer,
      contentPadding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 16,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colorSheme.error),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: colorSheme.primary),
      ),
      labelStyle: theme.textTheme.titleMedium,
      isDense: true,
      floatingLabelStyle: theme.textTheme.titleSmall,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintStyle: theme.textTheme.bodyLarge?.copyWith(
        color: colorSheme.onSurfaceVariant.withOpacity(0.4),
      ),
    ),
  );
}

extension ThemeDataExtension on ThemeData {
  ToastStyle get toastStyle => extension<ToastStyle>()!;
}

//todo: check if this style most be more generic or only for toast feat,
// here it can be added more properties of theme
class ToastStyle extends ThemeExtension<ToastStyle> {
  const ToastStyle({
    this.warningColor = const Color.fromRGBO(255, 149, 0, 1),
    this.errorColor = const Color.fromRGBO(255, 23, 68, 1),
    this.normalColor = const Color.fromARGB(255, 164, 0, 68),
    this.successColor = const Color.fromRGBO(52, 199, 89, 1),
    this.blueAccentColor = const Color.fromRGBO(15, 162, 255, 1),
    this.grayTextColor = const Color.fromRGBO(142, 142, 147, 1),
  });

  final Color successColor;
  final Color warningColor;
  final Color errorColor;
  final Color normalColor;
  final Color blueAccentColor;
  final Color grayTextColor;

  @override
  ToastStyle copyWith({
    Color? warningColor,
    Color? errorColor,
    Color? normalBlueColor,
    Color? successColor,
    Color? blueAccentColor,
    Color? grayTextColor,
  }) =>
      ToastStyle(
        warningColor: warningColor ?? this.warningColor,
        errorColor: errorColor ?? this.errorColor,
        normalColor: normalBlueColor ?? normalColor,
        successColor: successColor ?? this.successColor,
        blueAccentColor: blueAccentColor ?? this.blueAccentColor,
        grayTextColor: grayTextColor ?? this.grayTextColor,
      );

  @override
  ThemeExtension<ToastStyle> lerp(
    covariant ThemeExtension<ToastStyle>? other,
    double t,
  ) {
    if (other is! ToastStyle) {
      return this;
    }

    return ToastStyle(
      warningColor: Color.lerp(warningColor, other.warningColor, t)!,
      errorColor: Color.lerp(errorColor, other.errorColor, t)!,
      normalColor: Color.lerp(normalColor, other.normalColor, t)!,
      successColor: Color.lerp(successColor, other.successColor, t)!,
      grayTextColor: Color.lerp(grayTextColor, other.grayTextColor, t)!,
    );
  }
}
