import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/implementations/drift/repositories.dart';
import 'package:prepaid/src/common/models/lock_access_model.dart';

class LockAccessDbHandler extends DriftDbHandler<
    $LockAccessDriftModelTable, LockAccessDriftModelData> {
  LockAccessDbHandler({
    required super.db,
  });

  @override
  $LockAccessDriftModelTable get table => db.lockAccessDriftModel;

  @override
  Column<int> getId($LockAccessDriftModelTable table) => table.id;

  @override
  Insertable<LockAccessDriftModelData> toInsertable(
    LockAccessDriftModelData model,
  ) {
    return model.toCompanion(true);
  }
}

class LockAccessLocalRepository extends DriftLocalSingletonRepository<
    LockAccessModel,
    $LockAccessDriftModelTable,
    LockAccessDriftModelData> {
  LockAccessLocalRepository({required super.dbHandler});

  @override
  LockAccessModel toModel(LockAccessDriftModelData value) {
    return LockAccessModel(
      isLocked: value.isLocked,
    );
  }

  @override
  LockAccessDriftModelData toDataClass(
    LockAccessModel value,
  ) {
    return LockAccessDriftModelData(
      id: 0,
      isLocked: value.isLocked,
    );
  }
}
