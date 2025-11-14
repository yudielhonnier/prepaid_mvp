import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/merchant.dart';

class MerchantDbHandler
    extends DriftDbHandler<$MerchantDriftModelTable, MerchantDriftModelData> {
  MerchantDbHandler({
    required super.db,
  });

  @override
  $MerchantDriftModelTable get table => db.merchantDriftModel;

  @override
  Column<int> getId($MerchantDriftModelTable table) => table.id;

  @override
  Insertable<MerchantDriftModelData> toInsertable(
    MerchantDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class MerchantLocalRepository extends DriftLocalSingletonRepository<Merchant,
    $MerchantDriftModelTable, MerchantDriftModelData> {
  MerchantLocalRepository({required super.dbHandler});

  @override
  Merchant toModel(MerchantDriftModelData value) {
    return Merchant(
        merchantId: value.merchantId,
        terminalId: value.terminalId,
        canReleaseOrders: value.canReleaseOrders,
        tax: value.tax,
        allowExecutionOnlyMode: value.allowExecutionOnlyMode);
  }

  @override
  MerchantDriftModelData toDataClass(
    Merchant value,
  ) {
    return MerchantDriftModelData(
        id: 0,
        canReleaseOrders: value.canReleaseOrders,
        tax: value.tax,
        terminalId: value.terminalId,
        merchantId: value.merchantId,
        allowExecutionOnlyMode: value.allowExecutionOnlyMode);
  }
}
