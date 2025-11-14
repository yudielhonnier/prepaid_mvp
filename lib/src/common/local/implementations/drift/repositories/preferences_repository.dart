import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';

import 'package:prepaid/src/common/models/user_preferences.dart';

class PreferencesDbHandler extends DriftDbHandler<$PreferencesDriftModelTable,
    PreferencesDriftModelData> {
  PreferencesDbHandler({
    required super.db,
  });

  @override
  $PreferencesDriftModelTable get table => db.preferencesDriftModel;

  @override
  Column<int> getId($PreferencesDriftModelTable table) => table.id;

  @override
  Insertable<PreferencesDriftModelData> toInsertable(
    PreferencesDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class PreferencesLocalRepository extends DriftLocalSingletonRepository<
    UserPreferences, $PreferencesDriftModelTable, PreferencesDriftModelData> {
  PreferencesLocalRepository({required super.dbHandler});

  @override
  UserPreferences toModel(PreferencesDriftModelData value) {
    return UserPreferences(
      localization: value.localization,
      textScale: value.textScale,
      themeMode: value.themeMode,
    );
  }

  @override
  PreferencesDriftModelData toDataClass(
    UserPreferences value,
  ) {
    return PreferencesDriftModelData(
      id: 0,
      localization: value.localization,
      textScale: value.textScale,
      themeMode: value.themeMode,
    );
  }
}
