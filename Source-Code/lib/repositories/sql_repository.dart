import 'package:sqflite/sqflite.dart';

import '../database/strayspark_database.dart';

abstract class SqlRepository {
  const SqlRepository(this.database);

  final StraySparkDatabase database;

  Future<Database> get db => database.instance;

  Future<List<T>> readAll<T>(
    String table,
    T Function(Map<String, Object?>) fromMap, {
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
  }) async {
    final rows = await (await db).query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
    );
    return rows.map(fromMap).toList(growable: false);
  }

  Future<T?> readById<T>(
    String table,
    int id,
    T Function(Map<String, Object?>) fromMap,
  ) async {
    final rows = await (await db).query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : fromMap(rows.single);
  }

  Future<int> insert(String table, Map<String, Object?> values) async =>
      (await db).insert(table, values);

  Future<void> updateById(
    String table,
    int id,
    Map<String, Object?> values,
  ) async {
    final updated = await (await db).update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    _requireOneRow(updated, 'Record $id in $table was not found.');
  }

  Future<void> deleteById(String table, int id) async {
    final deleted = await (await db).delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
    _requireOneRow(deleted, 'Record $id in $table was not found.');
  }

  void _requireOneRow(int count, String message) {
    if (count != 1) throw StateError(message);
  }
}
