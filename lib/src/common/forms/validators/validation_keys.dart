import 'package:prepaid/l10n/l10n.dart';
import 'package:reactive_forms_annotations/reactive_forms_annotations.dart';

class ValidationKeys {
  /// Phone number related
  static const String phone = 'phone';
  static const String requiredPhoneNumber = 'requiredPhoneNumber';
  static const String invalidPhoneNumber = 'invalidPhoneNumber';
  static const String invalidCountry = 'invalidCountry';
  static const String required = ValidationMessage.required;
  static const String pattern = ValidationMessage.pattern;
  static const String number = ValidationMessage.number;
  static const String mustMatch = ValidationMessage.mustMatch;
  static const String minLength = ValidationMessage.minLength;
  static const String maxLength = ValidationMessage.maxLength;
  static const String email = ValidationMessage.email;
  static const String creditCard = ValidationMessage.creditCard;
  static const String max = ValidationMessage.max;
  static const String min = ValidationMessage.min;
  static const String equals = ValidationMessage.equals;
  static const String requiredTrue = ValidationMessage.requiredTrue;
  static const String compare = ValidationMessage.compare;
  static const String contains = ValidationMessage.contains;
  static const String any = ValidationMessage.any;
  static const String invalid = 'invalid';
}

Map<String, String Function(Object)> getDefaultValidationMessages(
  AppLocalizations l10n,
) {
  return {
    ValidationKeys.required: (Object value) => l10n.validationMsgRequired,
    ValidationKeys.pattern: (Object value) => l10n.validationMsgPattern,
    ValidationKeys.number: (Object value) => l10n.validationMsgNumber,
    ValidationKeys.mustMatch: (Object value) => l10n.validationMsgMustMatch,
    ValidationKeys.minLength: (Object value) =>
        l10n.validationMsgMinLength(value.toString()),
    ValidationKeys.maxLength: (Object value) =>
        l10n.validationMsgMaxLength(value.toString()),
    ValidationKeys.email: (Object value) => l10n.validationMsgEmail,
    ValidationKeys.creditCard: (Object value) => l10n.validationMsgCreditCard,
    ValidationKeys.max: (Object value) =>
        l10n.validationMsgMax(value.toString()),
    ValidationKeys.min: (Object value) =>
        l10n.validationMsgMin(value.toString()),
    ValidationKeys.equals: (Object value) =>
        l10n.validationMsgEqual(value.toString()),
    ValidationKeys.requiredTrue: (Object value) =>
        l10n.validationMsgRequiredTrue,
    ValidationKeys.compare: (Object value) => l10n.validationMsgCompare,
    ValidationKeys.contains: (Object value) => l10n.validationMsgContains,
    ValidationKeys.any: (Object value) => l10n.validationMsgAny,
    ValidationKeys.phone: (Object value) => l10n.validationMsgPhone,
    ValidationKeys.requiredPhoneNumber: (Object value) =>
        l10n.validationMsgRequiredPhone,
    ValidationKeys.invalidPhoneNumber: (Object value) =>
        l10n.validationMsgPhone,
    ValidationKeys.invalidCountry: (Object value) =>
        l10n.validationMsgInvalidCountry,
    ValidationKeys.invalid: (Object value) => l10n.invalidValue,
  };
}
