class PreOrderRequestModel {
  PreOrderRequestModel({
    required this.orderDate,
    required this.productMainCode,
    required this.amount,
    required this.fees,
    required this.feeType,
    this.vendorId = '',
    this.requestKey = '',
    this.phoneNumber = '',
    this.accountNumber = '',
    this.accountPin = '',
    this.purchaseId = '',
    this.licensePlate = '',
    this.paymentKeyWord = '',
    this.hasSunPassDocuments = false,
    this.altAccountNumber = '',
    this.addInfo1 = '',
    this.addInfo2 = '',
    this.customerName = '',
    this.senderName = '',
    this.senderAddress = '',
    this.countryCode = '',
    this.zipCode = '',
    this.senderPhoneNumber = '',
    this.accountEmail = '',
  });

  String orderDate;
  String productMainCode;
  double amount;
  double fees;
  int feeType;
  String? phoneNumber;
  String? accountNumber;
  String? accountPin;
  String? purchaseId;
  String? licensePlate;
  String? requestKey;
  String? paymentKeyWord;
  bool? hasSunPassDocuments;
  String? vendorId;
  String? altAccountNumber;
  String? addInfo1;
  String? addInfo2;
  String? customerName;
  String? senderName;
  String? senderAddress;
  String? countryCode;
  String? zipCode;
  String? senderPhoneNumber;
  String? accountEmail;
}
