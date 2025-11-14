abstract class AuthData {
  AuthData({
    required this.merchantId,
    required this.merchantPassword,
    required this.serialNumber,
    required this.terminalId,
    this.name,
    this.isMerchant = true,
  });

  final int merchantId;
  final String merchantPassword;
  final int terminalId;
  final String serialNumber;
  final String? name;
  final bool isMerchant;

  bool get isDemo;
  bool get isUnauthenticated;
}

class AuthDataClover extends AuthData {
  AuthDataClover({
    required super.merchantId,
    required super.terminalId,
    required super.serialNumber,
    String? merchantPassword,
  }) : super(merchantPassword: merchantPassword ?? '');

  @override
  bool get isDemo => merchantId == 834 && terminalId == 10000642;

  @override
  bool get isUnauthenticated => isDemo;
}

class AuthDataWeb extends AuthData {
  AuthDataWeb({
    required super.merchantId,
    required super.merchantPassword,
    required super.name,
    required super.isMerchant,
  }) : super(
          serialNumber: '',
          terminalId: 0,
        );

  @override
  bool get isDemo => false;

  @override
  bool get isUnauthenticated => merchantId == -1;
}
