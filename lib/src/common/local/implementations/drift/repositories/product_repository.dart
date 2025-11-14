import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/product.dart';

class ProductDbHandler
    extends DriftDbHandler<$ProductDriftModelTable, ProductDriftModelData> {
  ProductDbHandler({
    required super.db,
  });

  @override
  $ProductDriftModelTable get table => db.productDriftModel;

  @override
  Column<int> getId($ProductDriftModelTable table) => table.id;

  @override
  Insertable<ProductDriftModelData> toInsertable(
    ProductDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class ProductLocalRepository extends DriftLocalRepository<String, Product,
    $ProductDriftModelTable, ProductDriftModelData> {
  ProductLocalRepository({required super.dbHandler});

  @override
  Product toModel(ProductDriftModelData value) {
    return Product(
      name: value.name,
      askPhoneNumber: value.askPhoneNumber,
      barCodes: value.barCodes,
      countryCode3: value.countryCode3,
      grouperId: value.grouperId,
      carrierName: value.carrierName,
      categoryId: value.categoryId,
      code: value.code,
      country: value.country,
      countryCode: value.countryCode,
      denominations: value.denominations,
      dialCode: value.dialCode,
      disclaimer: value.disclaimer,
      extraDetails: value.extraDetails,
      feeType: value.feeType,
      fees: value.fees,
      imageDate: value.imageDate,
      instructions: value.instructions,
      maxAmount: value.maxAmount,
      minAmount: value.minAmount,
      transactionType: value.transactionType,
      inquiryId: value.inquiryId,
      typeId: value.typeId,
    );
  }

  @override
  int toDriftId(String id) {
    return id.hashCode;
  }

  @override
  ProductDriftModelData toDataClass(
    Product value,
  ) {
    return ProductDriftModelData(
      id: toDriftId(value.code),
      name: value.name,
      askPhoneNumber: value.askPhoneNumber,
      barCodes: value.barCodes,
      countryCode3: value.countryCode3,
      grouperId: value.grouperId,
      carrierName: value.carrierName,
      categoryId: value.categoryId,
      code: value.code,
      country: value.country,
      countryCode: value.countryCode,
      denominations: value.denominations,
      dialCode: value.dialCode,
      disclaimer: value.disclaimer,
      extraDetails: value.extraDetails,
      feeType: value.feeType,
      fees: value.fees,
      imageDate: value.imageDate,
      instructions: value.instructions,
      maxAmount: value.maxAmount,
      minAmount: value.minAmount,
      transactionType: value.transactionType,
      inquiryId: value.inquiryId,
      typeId: value.typeId,
    );
  }
}
