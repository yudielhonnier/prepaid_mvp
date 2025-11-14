import 'package:drift/drift.dart';
import 'package:prepaid/src/common/local/implementations/drift/database.dart';

abstract class DriftDbHandler<$TTable extends Table, TDriftModel> {
  DriftDbHandler({
    required this.db,
  });

  final AppDriftDb db;
  Column<int> getId($TTable table);
  Insertable<TDriftModel> toInsertable(TDriftModel model);
  TableInfo<$TTable, TDriftModel> get table;

  Future<TDriftModel?> get(int id) async {
    return (db.select(table)..where((tbl) => getId(tbl).equals(id)))
        .getSingleOrNull();
  }

  Future<List<TDriftModel?>> getMany({List<int>? keys}) async {
    if (keys != null) {
      return (db.select(table)..where((tbl) => getId(tbl).isIn(keys))).get();
    }
    return db.select(table).get();
  }

  Future<void> save(
    Insertable<TDriftModel> value,
  ) async {
    await db.into(table).insertOnConflictUpdate(value);
  }

  Future<void> saveMany(List<Insertable<TDriftModel>> values) async {
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(table, values);
    });
  }

  Future<void> delete(int id) async {
    await (db.delete(table)..where((tbl) => getId(tbl).equals(id))).go();
  }

  Future<void> deleteMany({List<int>? keys}) async {
    if (keys != null) {
      await (db.delete(table)..where((tbl) => getId(tbl).isIn(keys))).go();
    } else {
      await db.delete(table).go();
    }
  }
}
