import 'package:sqflite/sqflite.dart';

import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class SupplyRepository extends SqlRepository {
  const SupplyRepository(super.database);

  Future<List<Supply>> getAll({bool? activeOnly, String? search}) {
    final filters = <String>[];
    final args = <Object?>[];
    if (activeOnly != null) {
      filters.add('is_active = ?');
      args.add(activeOnly ? 1 : 0);
    }
    if (search?.trim().isNotEmpty == true) {
      final pattern = '%${search!.trim()}%';
      filters.add('(name LIKE ? OR category LIKE ?)');
      args.addAll([pattern, pattern]);
    }
    return readAll(
      'supplies',
      Supply.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<Supply?> getById(int id) => readById('supplies', id, Supply.fromMap);

  Future<int> create(Supply supply) => insert('supplies', supply.toMap());

  Future<void> update(int id, Supply supply) {
    final values = supply.toMap()..remove('id');
    return updateById('supplies', id, values);
  }

  Future<void> setActive(int id, bool isActive) =>
      updateById('supplies', id, {'is_active': isActive ? 1 : 0});

  Future<void> delete(int id) => deleteById('supplies', id);

  Future<List<PointSupplyStock>> getStock({
    int? feedingPointId,
    bool lowOnly = false,
  }) async {
    final filters = <String>[];
    final args = <Object?>[];
    if (feedingPointId != null) {
      filters.add('fps.feeding_point_id = ?');
      args.add(feedingPointId);
    }
    if (lowOnly) filters.add('fps.quantity_on_hand <= fps.low_stock_at');
    final rows = await (await db).rawQuery('''
      SELECT fps.feeding_point_id, fps.supply_id, fp.name AS feeding_point_name,
             s.name AS supply_name, s.unit, fps.quantity_on_hand, fps.low_stock_at
      FROM feeding_point_supplies fps
      JOIN feeding_points fp ON fp.id = fps.feeding_point_id
      JOIN supplies s ON s.id = fps.supply_id
      ${filters.isEmpty ? '' : 'WHERE ${filters.join(' AND ')}'}
      ORDER BY fp.name COLLATE NOCASE, s.name COLLATE NOCASE
    ''', args);
    return rows.map(PointSupplyStock.fromMap).toList(growable: false);
  }

  Future<void> setStock({
    required int feedingPointId,
    required int supplyId,
    required double quantityOnHand,
    required double lowStockAt,
  }) async {
    await (await db).insert('feeding_point_supplies', {
      'feeding_point_id': feedingPointId,
      'supply_id': supplyId,
      'quantity_on_hand': quantityOnHand,
      'low_stock_at': lowStockAt,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> removeStock({
    required int feedingPointId,
    required int supplyId,
  }) async {
    final deleted = await (await db).delete(
      'feeding_point_supplies',
      where: 'feeding_point_id = ? AND supply_id = ?',
      whereArgs: [feedingPointId, supplyId],
    );
    if (deleted != 1) {
      throw StateError(
        'No stock record exists for feeding point $feedingPointId and supply $supplyId.',
      );
    }
  }
}
