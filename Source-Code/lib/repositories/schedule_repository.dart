import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class ScheduleRepository extends SqlRepository {
  const ScheduleRepository(super.database);

  Future<List<FeedingSchedule>> getAll({
    int? feedingPointId,
    int? weekday,
    bool? activeOnly,
  }) {
    final filters = <String>[];
    final args = <Object?>[];
    if (feedingPointId != null) {
      filters.add('feeding_point_id = ?');
      args.add(feedingPointId);
    }
    if (weekday != null) {
      filters.add('weekday = ?');
      args.add(weekday);
    }
    if (activeOnly != null) {
      filters.add('is_active = ?');
      args.add(activeOnly ? 1 : 0);
    }
    return readAll(
      'schedules',
      FeedingSchedule.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'weekday, local_time, title COLLATE NOCASE',
    );
  }

  Future<FeedingSchedule?> getById(int id) =>
      readById('schedules', id, FeedingSchedule.fromMap);

  Future<int> create(FeedingSchedule schedule) =>
      insert('schedules', schedule.toMap());

  Future<void> update(int id, FeedingSchedule schedule) {
    final values = schedule.toMap()..remove('id');
    return updateById('schedules', id, values);
  }

  Future<void> setActive(int id, bool isActive) =>
      updateById('schedules', id, {'is_active': isActive ? 1 : 0});

  Future<void> delete(int id) => deleteById('schedules', id);
}
