import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database_handler.dart';
import 'package:prepaid/src/common/local/repositories/local_repository.dart';

abstract class DriftLocalRepository<KeyType, T, $TTable extends Table,
    TDriftModel> extends LocalRepository<KeyType, T> {
  DriftLocalRepository({
    required this.dbHandler,
  });

  DriftDbHandler<$TTable, TDriftModel> dbHandler;

  TDriftModel toDataClass(T value);
  int toDriftId(KeyType id);
  T toModel(TDriftModel value);

  @override
  Future<T?> get(KeyType id) async {
    final value = await dbHandler.get(toDriftId(id));
    return value == null ? null : toModel(value);
  }

  @override
  Future<List<T>> getMany({List<KeyType>? keys}) async {
    final values = await dbHandler.getMany(
      keys: keys?.map(toDriftId).toList(),
    );
    return values
        .where((e) => e != null)
        .map((e) => toModel(e as TDriftModel))
        .toList();
  }

  @override
  Future<void> save(
    T value,
  ) async {
    await dbHandler.save(dbHandler.toInsertable(toDataClass(value)));
  }

  @override
  Future<void> saveMany(List<T> values) async {
    await dbHandler.saveMany(
      values.map((e) => dbHandler.toInsertable(toDataClass(e))).toList(),
    );
  }

  @override
  Future<void> delete(KeyType id) async {
    await dbHandler.delete(toDriftId(id));
  }

  @override
  Future<void> deleteMany({List<KeyType>? keys}) async {
    await dbHandler.deleteMany(
      keys: keys?.map(toDriftId).toList(),
    );
  }
}

mixin StringKeyDriftRepository {
  int toDriftId(String id) => id.hashCode;
}

abstract class DriftLocalSingletonRepository<T, $TTable extends Table,
    TDriftModel> extends LocalSingletonRepository<T> {
  DriftLocalSingletonRepository({
    required this.dbHandler,
  });

  DriftDbHandler<$TTable, TDriftModel> dbHandler;

  TDriftModel toDataClass(T value);
  T toModel(TDriftModel value);

  @override
  Future<T?> get() async {
    final value = await dbHandler.get(0);
    return value == null ? null : toModel(value);
  }

  @override
  Future<void> save(
    T value,
  ) async {
    await dbHandler.save(dbHandler.toInsertable(toDataClass(value)));
  }

  @override
  Future<void> delete() async {
    await dbHandler.delete(0);
  }
}
