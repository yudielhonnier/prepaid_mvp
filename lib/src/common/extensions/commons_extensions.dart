import 'package:prepaid/l10n/l10n.dart';

extension CreditCardExpiration on String {
  String get expirationMonthYear {
    try {
      final date = DateTime.parse(this);
      final twoDigitYear = date.year.toString().substring(2);
      final twoDigitMonth = date.month.toString().padLeft(2, '0');
      return '$twoDigitMonth/$twoDigitYear';
    } catch (_) {
      return '';
    }
  }
}

extension Iso8061SerializableDateTime on DateTime {
  String toJson() => toIso8601String();

  static DateTime todayFirst({DateTime? actual}) {
    final now = actual ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static DateTime todayLast({DateTime? actual}) {
    final now = actual ?? DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59);
  }
}

extension DateTimeExtension on DateTime {
  String formattedDate(AppLocalizations l10n) {
    final monthNames = [
      l10n.jan,
      l10n.feb,
      l10n.mar,
      l10n.apr,
      l10n.may,
      l10n.jun,
      l10n.jul,
      l10n.aug,
      l10n.sep,
      l10n.oct,
      l10n.nov,
      l10n.dec,
    ];

    final month = monthNames[this.month - 1].padLeft(2, '0');
    final day = this.day.toString().padLeft(2, '0');
    final year = this.year.toString();

    return '$month. $day, $year';
  }

  String get expirationDate =>
      '${month.toString().padLeft(2, '0')}${year % 100}';

  String get expirationDateMask =>
      '${month.toString().padLeft(2, '0')}/${year % 100}';

  String get formattedHour {
    final hour12 = this.hour > 12 ? this.hour - 12 : this.hour;
    final hour = hour12.toString().padLeft(2, '0');
    final minute = this.minute.toString().padLeft(2, '0');
    final period = this.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String formattedDateHour(AppLocalizations l10n) {
    return '${formattedDate(l10n)} - $formattedHour';
  }

  static DateTime todayFirst({DateTime? actual}) {
    final now = actual ?? DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static DateTime todayLast({DateTime? actual}) {
    final now = actual ?? DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59);
  }

  static DateTime tomorrowLast({DateTime? actual}) {
    final now = actual ?? DateTime.now().add(const Duration(days: 1));
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }
}

extension StringExtensionon on String {
  ///Get parsed double. Return null on exception
  double? get doubleTryParsed {
    return double.tryParse(this);
  }

  ///Get parsed int. Return null on exception
  int? get intTryParsed {
    return int.tryParse(this);
  }

  ///Get parsed double.
  double get doubleParsed {
    return double.parse(this);
  }

  ///Get parsed int.
  int get intParsed {
    return int.parse(this);
  }

  String get formatPhoneNumber {
    if (length != 10) return this;
    final cleanNumber = replaceAll(RegExp(r'\D'), '').substring(1);
    if (cleanNumber.length != 10) {
      return this; // No se puede formatear si no tiene 10 dígitos
    }
    return '(${cleanNumber.substring(0, 3)}) ${cleanNumber.substring(3, 6)}-${cleanNumber.substring(6)}';
  }

  String get fileExtension {
    final List<String> parts = split('.');
    if (parts.length > 1) {
      return parts.last;
    }
    return '';
  }

  DateTime? get expirationDate {
    return switch (split('/')) {
      [final String month, final String year] => DateTime(
          2000 + year.intParsed,
          month.intParsed,
        ),
      _ => null,
    };
  }
}

extension StringExtension on String? {
  DateTime? fromJson() {
    try {
      if (this == null) return null;
      return DateTime.parse(
        this!
          ..replaceAll(' ', 'T')
          ..split('.').first,
      );
    } catch (e) {
      return null;
    }
  }

  bool get isNullOrEmpty => this == null || this!.isEmpty;

  bool get isNotNullOrEmpty => !isNullOrEmpty;
}

extension ListNullOrEmptyCheck on List<Object?> {
  bool allNullOrEmptyStrings() {
    if (isEmpty) {
      return true;
    }
    bool result = true;

    for (final item in this) {
      if (item != null) {
        if (item is String && item.isNotEmpty) {
          result = false;
          break;
        }
      }
    }

    return result;
  }
}
