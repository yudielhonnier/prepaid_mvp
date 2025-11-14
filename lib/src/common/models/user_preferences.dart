// ignore_for_file: public_member_api_docs, sort_constructors_first
// import 'dart:io';

import 'package:flutter/material.dart';
import 'package:prepaid/l10n/l10n.dart';

class UserPreferences {
  const UserPreferences({
    required this.themeMode,
    required this.localization,
    required this.textScale,
  });

  final int themeMode;
  final String localization;
  final double textScale;
}

extension UserPreferenceLocalExtension on UserPreferences? {
  ThemeMode get theme =>
      ThemeMode.values[this?.themeMode ?? ThemeMode.system.index];

  String get localeOrDefault => this?.localization ?? defaultLocale();
  Locale get locale => Locale(this?.localization ?? defaultLocale());
}

String defaultLocale() {
  const sysLocale = 'en';
  if (AppLocalizations.supportedLocales
      .map((e) => e.toString())
      .contains(sysLocale)) {
    return sysLocale;
  }
  return 'en';
}
