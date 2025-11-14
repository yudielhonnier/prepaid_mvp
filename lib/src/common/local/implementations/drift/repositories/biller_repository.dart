import 'dart:convert';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';

class BillerDbHandler
    extends DriftDbHandler<$BillerDriftModelTable, BillerDriftModelData> {
  BillerDbHandler({
    required super.db,
  });

  @override
  $BillerDriftModelTable get table => db.billerDriftModel;

  @override
  Column<int> getId($BillerDriftModelTable table) => table.id;

  @override
  Insertable<BillerDriftModelData> toInsertable(
    BillerDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class BillerLocalRepository extends DriftLocalRepository<String, BillerModel,
    $BillerDriftModelTable, BillerDriftModelData> {
  BillerLocalRepository({required super.dbHandler});

  @override
  BillerModel toModel(BillerDriftModelData value) {
    return BillerModel.fromJson(jsonDecode(value.json) as Map<String, dynamic>);
  }

  @override
  int toDriftId(String id) {
    return id.hashCode;
  }

  @override
  BillerDriftModelData toDataClass(
    BillerModel value,
  ) {
    return BillerDriftModelData(
      id: toDriftId(value.productId),
      billerId: value.productId,
      json: jsonEncode(value.toJson()),
    );
  }
}
