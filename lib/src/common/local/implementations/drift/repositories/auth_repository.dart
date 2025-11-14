import 'package:blackstone_pos_api/blackstone_pos_api.dart';
import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/user_auth.dart';

class AuthDbHandler
    extends DriftDbHandler<$AuthDriftModelTable, AuthDriftModelData> {
  AuthDbHandler({
    required super.db,
  });

  @override
  $AuthDriftModelTable get table => db.authDriftModel;

  @override
  Column<int> getId($AuthDriftModelTable table) => table.id;

  @override
  Insertable<AuthDriftModelData> toInsertable(
    AuthDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class AuthLocalRepository extends DriftLocalSingletonRepository<UserAuth,
    $AuthDriftModelTable, AuthDriftModelData> {
  AuthLocalRepository({required super.dbHandler});

  @override
  UserAuth toModel(AuthDriftModelData value) {
    return UserAuth(
      merchantId: value.merchantId,
    );
  }

  @override
  AuthDriftModelData toDataClass(
    UserAuth value,
  ) {
    return AuthDriftModelData(
      id: 0,
      merchantId: value.merchantId,
    );
  }
}

// TODO: The handler shlould extend the DriftDbHandler class,
// TODO: and a repository should extend the DriftLocalSingletonRepository class

class AuthNewDbHandler {
  AuthNewDbHandler({
    required this.db,
  });

  final AppDriftDb db;

  Future<AuthNewDriftModelData?> getAuth() async {
    return (db.select(db.authNewDriftModel)..where((t) => t.id.equals(0)))
        .getSingleOrNull();
  }

  Future<int> saveAuth(AuthNewDriftModelData authData) async {
    return db.into(db.authNewDriftModel).insertOnConflictUpdate(authData);
  }

  Future<int> deleteAuth() async {
    return db.delete(db.authNewDriftModel).go();
  }
}

extension AuthNewLocalRepositoryExtension on AuthNewDriftModelData {
  LoginNewModel toModel() {
    return LoginNewModel(
      merchantId: merchantId.toString(),
      merchantPassword: merchantPassword,
      isMerchant: isMerchant,
    );
  }
}

extension LoginNewModelExtension on LoginNewModel {
  AuthNewDriftModelData toDataClass() {
    return AuthNewDriftModelData(
      id: 0,
      merchantId: int.parse(merchantId),
      merchantPassword: merchantPassword,
      isMerchant: isMerchant ?? false,
    );
  }
}

class AuthNewLocalRepository extends AuthNewDbHandler {
  AuthNewLocalRepository({required super.db});

  // final AuthNewDbHandler dbHandler;

  LoginNewModel toModel(AuthNewDriftModelData value) {
    return LoginNewModel(
      merchantId: value.merchantId.toString(),
      merchantPassword: value.merchantPassword,
      isMerchant: value.isMerchant,
    );
  }

  AuthNewDriftModelData toDataClass(
    LoginNewModel value,
  ) {
    return AuthNewDriftModelData(
      id: 0,
      merchantId: int.parse(value.merchantId),
      merchantPassword: value.merchantPassword,
      isMerchant: value.isMerchant ?? false,
    );
  }
}
