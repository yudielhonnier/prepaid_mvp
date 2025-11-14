import 'package:blackstone_pos_api/blackstone_pos_api.dart';

class Product {
  Product({
    required this.code,
    required this.name,
    required this.denominations,
    required this.barCodes,
    required this.feeType,
    required this.fees,
    required this.minAmount,
    required this.maxAmount,
    required this.country,
    required this.carrierName,
    required this.imageDate,
    required this.askPhoneNumber,
    required this.disclaimer,
    required this.instructions,
    required this.countryCode,
    required this.countryCode3,
    required this.dialCode,
    required this.extraDetails,
    required this.transactionType,
    required this.grouperId,
    required this.inquiryId,
    required this.typeId,
    required this.categoryId,
  });

  final String code;
  final String name;
  final List<String> denominations;
  final List<String> barCodes;
  final int feeType; // 1 = fixed, 0 = percentage
  final double fees;
  final double minAmount;
  final double maxAmount;
  final String country;
  final String carrierName;
  final String? imageDate;
  final bool askPhoneNumber;
  final String? disclaimer;
  final String instructions;
  final String countryCode;
  final String countryCode3;
  final String dialCode;
  final int extraDetails;
  final String transactionType;
  final int grouperId;
  final String inquiryId;
  final ProductType typeId;
  final ProductCategory categoryId;
}

extension ProductExtensions on Product {
  // To ProductModel
  ProductModel get asModel => ProductModel(
        code: code,
        name: name,
        denominations: denominations,
        barCodes: barCodes,
        feeType: feeType,
        fees: fees,
        minAmount: minAmount,
        maxAmount: maxAmount,
        country: country,
        carrierName: carrierName,
        imageDate: imageDate,
        askPhoneNumber: askPhoneNumber,
        disclaimer: disclaimer,
        instructions: instructions,
        countryCode: countryCode,
        countryCode3: countryCode3,
        dialCode: dialCode,
        extraDetails: extraDetails,
        transactionType: transactionType,
        grouperId: grouperId,
        inquiryId: inquiryId,
        typeId: typeId,
        categoryId: categoryId,
      );

  // from ProductModel
  static Product fromModel(ProductModel model) => Product(
        code: model.code,
        name: model.name,
        denominations: model.denominations,
        barCodes: model.barCodes,
        feeType: model.feeType,
        fees: model.fees,
        minAmount: model.minAmount,
        maxAmount: model.maxAmount,
        country: model.country,
        carrierName: model.carrierName,
        imageDate: model.imageDate,
        askPhoneNumber: model.askPhoneNumber,
        disclaimer: model.disclaimer,
        instructions: model.instructions,
        countryCode: model.countryCode,
        countryCode3: model.countryCode3,
        dialCode: model.dialCode,
        extraDetails: model.extraDetails,
        transactionType: model.transactionType,
        grouperId: model.grouperId,
        inquiryId: model.inquiryId,
        typeId: model.typeId,
        categoryId: model.categoryId,
      );
}
