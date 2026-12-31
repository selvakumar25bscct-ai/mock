import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class FeedingPointRepository extends SqlRepository {
  const FeedingPointRepository(super.database);

  Future<List<FeedingPoint>> getAll({bool? activeOnly, String? search}) {
    final filters = <String>[];
    final args = <Object?>[];
    if (activeOnly != null) {
      filters.add('is_active = ?');
      args.add(activeOnly ? 1 : 0);
    }
    if (search?.trim().isNotEmpty == true) {
      final pattern = '%${search!.trim()}%';
      filters.add('(name LIKE ? OR address LIKE ?)');
      args.addAll([pattern, pattern]);
    }
    return readAll(
      'feeding_points',
      FeedingPoint.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'is_active DESC, name COLLATE NOCASE',
    );
  }

  Future<FeedingPoint?> getById(int id) =>
      readById('feeding_points', id, FeedingPoint.fromMap);

  Future<int> create(FeedingPoint point) =>
      insert('feeding_points', point.toMap());

  Future<void> update(int id, FeedingPoint point) {
    final values = point.toMap()..remove('id');
    return updateById('feeding_points', id, values);
  }

  Future<void> setActive(int id, bool isActive) =>
      updateById('feeding_points', id, {'is_active': isActive ? 1 : 0});

  Future<void> delete(int id) => deleteById('feeding_points', id);
}
