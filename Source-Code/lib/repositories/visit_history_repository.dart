import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class VisitHistoryRepository extends SqlRepository {
  const VisitHistoryRepository(super.database);

  Future<List<VisitHistory>> getAll({
    int? volunteerId,
    int? feedingPointId,
    DateTime? completedFrom,
    DateTime? completedThrough,
  }) {
    final filters = <String>[];
    final args = <Object?>[];
    if (volunteerId != null) {
      filters.add('volunteer_id = ?');
      args.add(volunteerId);
    }
    if (feedingPointId != null) {
      filters.add('feeding_point_id = ?');
      args.add(feedingPointId);
    }
    if (completedFrom != null) {
      filters.add('completed_at >= ?');
      args.add(completedFrom.toIso8601String());
    }
    if (completedThrough != null) {
      filters.add('completed_at <= ?');
      args.add(completedThrough.toIso8601String());
    }
    return readAll(
      'visit_history',
      VisitHistory.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'completed_at DESC',
    );
  }

  Future<VisitHistory?> getById(int id) =>
      readById('visit_history', id, VisitHistory.fromMap);

  Future<List<VisitSupplyUse>> getSupplyUses(int visitHistoryId) async {
    final rows = await (await db).rawQuery(
      '''
      SELECT vsu.visit_history_id, vsu.supply_id, s.name AS supply_name,
             s.unit, vsu.quantity
      FROM visit_supply_uses vsu
      JOIN supplies s ON s.id = vsu.supply_id
      WHERE vsu.visit_history_id = ?
      ORDER BY s.name COLLATE NOCASE
      ''',
      [visitHistoryId],
    );
    return rows.map(VisitSupplyUse.fromMap).toList(growable: false);
  }
}
