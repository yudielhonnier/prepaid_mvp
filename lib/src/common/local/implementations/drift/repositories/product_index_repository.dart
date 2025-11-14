import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/product_index.dart';

class ProductIndexDbHandler extends DriftDbHandler<$ProductIndexDriftModelTable,
    ProductIndexDriftModelData> {
  ProductIndexDbHandler({
    required super.db,
  });

  @override
  $ProductIndexDriftModelTable get table => db.productIndexDriftModel;

  @override
  Column<int> getId($ProductIndexDriftModelTable table) => table.id;

  @override
  Insertable<ProductIndexDriftModelData> toInsertable(
    ProductIndexDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class ProductIndexLocalRepository extends DriftLocalRepository<String,
    ProductIndex, $ProductIndexDriftModelTable, ProductIndexDriftModelData> {
  ProductIndexLocalRepository({required super.dbHandler});

  @override
  ProductIndex toModel(ProductIndexDriftModelData value) {
    return ProductIndex(
      index: value.index,
      productCode: value.productCode,
      productName: value.productName,
    );
  }

  @override
  int toDriftId(String id) {
    return id.hashCode;
  }

  @override
  ProductIndexDriftModelData toDataClass(
    ProductIndex value,
  ) {
    return ProductIndexDriftModelData(
      id: toDriftId(value.productCode),
      index: value.index,
      productCode: value.productCode,
      productName: value.productName,
    );
  }
}
