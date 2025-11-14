import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/grouper.dart';

class ProductGrouperDbHandler extends DriftDbHandler<
    $ProductGrouperDriftModelTable, ProductGrouperDriftModelData> {
  ProductGrouperDbHandler({
    required super.db,
  });

  @override
  $ProductGrouperDriftModelTable get table => db.productGrouperDriftModel;

  @override
  Column<int> getId($ProductGrouperDriftModelTable table) => table.id;

  @override
  Insertable<ProductGrouperDriftModelData> toInsertable(
    ProductGrouperDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class ProductGrouperLocalRepository extends DriftLocalRepository<int, Grouper,
    $ProductGrouperDriftModelTable, ProductGrouperDriftModelData> {
  ProductGrouperLocalRepository({required super.dbHandler});

  @override
  Grouper toModel(ProductGrouperDriftModelData value) {
    return Grouper(
      carrierId: value.carrierId,
      countryCode2: value.countryCode2,
      countryCode3: value.countryCode3,
      countryName: value.countryName,
      grouperId: value.grouperId,
      inquiryId: value.inquiryId,
      name: value.name,
      status: value.status,
    );
  }

  @override
  int toDriftId(int id) {
    return id;
  }

  @override
  ProductGrouperDriftModelData toDataClass(
    Grouper value,
  ) {
    return ProductGrouperDriftModelData(
      id: toDriftId(value.grouperId),
      carrierId: value.carrierId,
      countryCode2: value.countryCode2,
      countryCode3: value.countryCode3,
      countryName: value.countryName,
      grouperId: value.grouperId,
      name: value.name,
      status: value.status,
    );
  }
}
