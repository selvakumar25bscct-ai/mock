import '../models/strayspark_models.dart';
import 'sql_repository.dart';

/// Repository for user accounts with role-based access control.
class UserRepository extends SqlRepository {
  const UserRepository(super.database);

  Future<List<User>> getAll({bool? activeOnly}) {
    final filters = <String>[];
    final args = <Object?>[];
    if (activeOnly != null) {
      filters.add('is_active = ?');
      args.add(activeOnly ? 1 : 0);
    }
    return readAll(
      'users',
      User.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'role ASC, name COLLATE NOCASE',
    );
  }

  Future<User?> getById(int id) =>
      readById('users', id, User.fromMap);

  Future<User?> getByUsername(String username) {
    return readAll(
      'users',
      User.fromMap,
      where: 'username = ?',
      whereArgs: [username.trim()],
    ).then((users) => users.firstOrNull);
  }

  Future<int> create(User user) =>
      insert('users', user.toMap());

  Future<void> update(int id, User user) {
    final values = user.toMap()..remove('id');
    return updateById('users', id, values);
  }

  Future<void> setActive(int id, bool isActive) =>
      updateById('users', id, {'is_active': isActive ? 1 : 0});

  Future<void> delete(int id) => deleteById('users', id);
}
