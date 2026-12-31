import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class VolunteerRepository extends SqlRepository {
  const VolunteerRepository(super.database);

  Future<List<Volunteer>> getAll({bool? activeOnly, String? search}) {
    final filters = <String>[];
    final args = <Object?>[];
    if (activeOnly != null) {
      filters.add('is_active = ?');
      args.add(activeOnly ? 1 : 0);
    }
    if (search?.trim().isNotEmpty == true) {
      final pattern = '%${search!.trim()}%';
      filters.add('(name LIKE ? OR service_area LIKE ? OR phone LIKE ?)');
      args.addAll([pattern, pattern, pattern]);
    }
    return readAll(
      'volunteers',
      Volunteer.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'name COLLATE NOCASE',
    );
  }

  Future<Volunteer?> getById(int id) =>
      readById('volunteers', id, Volunteer.fromMap);

  Future<int> create(Volunteer volunteer) =>
      insert('volunteers', volunteer.toMap());

  Future<void> update(int id, Volunteer volunteer) {
    final values = volunteer.toMap()..remove('id');
    return updateById('volunteers', id, values);
  }

  Future<void> setActive(int id, bool isActive) =>
      updateById('volunteers', id, {'is_active': isActive ? 1 : 0});

  Future<void> delete(int id) => deleteById('volunteers', id);
}
