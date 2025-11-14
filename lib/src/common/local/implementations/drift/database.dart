import 'dart:convert';

import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/connection/connection.dart'
    as impl;

// assuming that your file is called filename.dart. This will give an error at
// first, but it's needed for drift to know about the generated code
part 'database.g.dart';

class BillerDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  TextColumn get billerId => text().unique().withDefault(const Constant(''))();
  TextColumn get json => text().withDefault(const Constant(''))();
}

class AppConfigurationDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  DateTimeColumn get lastUpdate => dateTime()
      .nullable()
      .withDefault(Constant(DateTime.fromMillisecondsSinceEpoch(0)))();
}

class AuthDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  TextColumn get merchantId => text()();
}

class MerchantDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get canReleaseOrders => integer().withDefault(const Constant(0))();
  IntColumn get merchantId => integer().withDefault(const Constant(0))();
  RealColumn get tax => real().withDefault(const Constant(0))();
  IntColumn get terminalId => integer().withDefault(const Constant(0))();
  BoolColumn get allowExecutionOnlyMode =>
      boolean().withDefault(const Constant(false))();
}

class ProductGrouperDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get carrierId => integer().withDefault(const Constant(0))();
  IntColumn get grouperId => integer().withDefault(const Constant(0))();
  IntColumn get status => integer().withDefault(const Constant(0))();

  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get countryCode2 => text().withDefault(const Constant(''))();
  TextColumn get countryCode3 => text().withDefault(const Constant(''))();
  TextColumn get countryName => text().withDefault(const Constant(''))();
  TextColumn get inquiryId =>
      text().nullable().withDefault(const Constant(''))();
}

class ProductIndexDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get index => integer().withDefault(const Constant(0))();

  TextColumn get productCode => text().withDefault(const Constant(''))();
  TextColumn get productName => text().withDefault(const Constant(''))();
}

class LockAccessDriftModel extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};

  BoolColumn get isLocked => boolean().withDefault(const Constant(true))();
}

class ProductDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  TextColumn get code => text().unique().withDefault(const Constant(''))();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get denominations => text().map(ListInColumnConverter())();
  TextColumn get barCodes => text().map(ListInColumnConverter())();
  IntColumn get feeType => integer().withDefault(const Constant(0))();
  RealColumn get fees => real().withDefault(const Constant(0))();
  RealColumn get minAmount => real().withDefault(const Constant(0))();
  RealColumn get maxAmount => real().withDefault(const Constant(0))();
  TextColumn get country => text().withDefault(const Constant(''))();
  TextColumn get carrierName => text().withDefault(const Constant(''))();
  TextColumn get imageDate =>
      text().nullable().withDefault(const Constant(''))();
  BoolColumn get askPhoneNumber =>
      boolean().withDefault(const Constant(true))();
  TextColumn get disclaimer =>
      text().nullable().withDefault(const Constant(''))();
  TextColumn get instructions => text().withDefault(const Constant(''))();
  TextColumn get countryCode => text().withDefault(const Constant(''))();
  TextColumn get countryCode3 => text().withDefault(const Constant(''))();
  TextColumn get dialCode => text().withDefault(const Constant(''))();
  IntColumn get extraDetails => integer().withDefault(const Constant(0))();
  TextColumn get transactionType => text().withDefault(const Constant(''))();
  IntColumn get grouperId => integer().withDefault(const Constant(0))();
  TextColumn get inquiryId => text().withDefault(const Constant(''))();
  IntColumn get typeId =>
      intEnum<ProductType>().withDefault(const Constant(0))();
  IntColumn get categoryId =>
      intEnum<ProductCategory>().withDefault(const Constant(0))();
}

class AuthNewDriftModel extends Table {
  IntColumn get id => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {id};
  IntColumn get merchantId => integer()();
  TextColumn get merchantPassword => text()();
  BoolColumn get isMerchant => boolean().withDefault(const Constant(true))();
  TextColumn get name => text().nullable()();
}

class PreferencesDriftModel extends Table {
  IntColumn get id => integer()();
  @override
  Set<Column> get primaryKey => {id};

  IntColumn get themeMode => integer().withDefault(const Constant(0))();
  RealColumn get textScale => real().withDefault(const Constant(1))();
  TextColumn get localization =>
      text().withDefault(const Constant('en'))(); // TODO: change to enum
}

@DriftDatabase(
  tables: [
    AppConfigurationDriftModel,
    AuthDriftModel,
    MerchantDriftModel,
    ProductDriftModel,
    ProductGrouperDriftModel,
    ProductIndexDriftModel,
    PreferencesDriftModel,
    BillerDriftModel,
    AuthNewDriftModel,
    LockAccessDriftModel,
  ],
)
class AppDriftDb extends _$AppDriftDb {
  AppDriftDb() : super(impl.connect());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Add the new table
          await m.createTable(lockAccessDriftModel);
        }

        if (from < 3) {
          await m.addColumn(
              merchantDriftModel, merchantDriftModel.allowExecutionOnlyMode);
        }
      },
    );
  }
}

class ListInColumnConverter extends TypeConverter<List<String>, String> {
  @override
  List<String> fromSql(String fromDb) {
    return (jsonDecode(fromDb) as List).cast<String>();
  }

  @override
  String toSql(List<String> value) {
    return jsonEncode(value);
  }
}
