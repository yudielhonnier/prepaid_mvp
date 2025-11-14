import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/app_configuration.dart';

class AppConfigurationDbHandler extends DriftDbHandler<
    $AppConfigurationDriftModelTable, AppConfigurationDriftModelData> {
  AppConfigurationDbHandler({
    required super.db,
  });

  @override
  $AppConfigurationDriftModelTable get table => db.appConfigurationDriftModel;

  @override
  Column<int> getId($AppConfigurationDriftModelTable table) => table.id;

  @override
  Insertable<AppConfigurationDriftModelData> toInsertable(
    AppConfigurationDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class AppConfigurationLocalRepository extends DriftLocalSingletonRepository<
    AppConfiguration,
    $AppConfigurationDriftModelTable,
    AppConfigurationDriftModelData> {
  AppConfigurationLocalRepository({required super.dbHandler});

  @override
  AppConfiguration toModel(AppConfigurationDriftModelData value) {
    return AppConfiguration(
      lastUpdate: value.lastUpdate,
    );
  }

  @override
  AppConfigurationDriftModelData toDataClass(
    AppConfiguration value,
  ) {
    return AppConfigurationDriftModelData(
      id: 0,
      lastUpdate: value.lastUpdate,
    );
  }
}
