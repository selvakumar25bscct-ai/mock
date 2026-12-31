import '../models/strayspark_models.dart';
import 'sql_repository.dart';

class DutyRepository extends SqlRepository {
  const DutyRepository(super.database);

  Future<List<Duty>> getAll({
    int? scheduleId,
    int? volunteerId,
    DutyStatus? status,
    DateTime? dueFrom,
    DateTime? dueThrough,
  }) {
    final filters = <String>[];
    final args = <Object?>[];
    if (scheduleId != null) {
      filters.add('schedule_id = ?');
      args.add(scheduleId);
    }
    if (volunteerId != null) {
      filters.add('volunteer_id = ?');
      args.add(volunteerId);
    }
    if (status != null) {
      filters.add('status = ?');
      args.add(status.value);
    }
    if (dueFrom != null) {
      filters.add('due_at >= ?');
      args.add(dueFrom.toIso8601String());
    }
    if (dueThrough != null) {
      filters.add('due_at <= ?');
      args.add(dueThrough.toIso8601String());
    }
    return readAll(
      'duties',
      Duty.fromMap,
      where: filters.isEmpty ? null : filters.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'due_at',
    );
  }

  Future<Duty?> getById(int id) => readById('duties', id, Duty.fromMap);

  Future<int> create(Duty duty) async {
    final values = duty.toMap();
    if (duty.volunteerId != null && duty.status == DutyStatus.open) {
      values['status'] = DutyStatus.assigned.value;
    }
    return insert('duties', values);
  }

  Future<void> update(int id, Duty duty) {
    final values = duty.toMap()..remove('id');
    return updateById('duties', id, values);
  }

  Future<void> delete(int id) => deleteById('duties', id);

  /// Returns true when [volunteerId] already has a non-terminal duty whose
  /// due time falls on the same date as [dueAt]. Optionally excludes one duty
  /// (useful when reassigning an existing duty).
  Future<bool> hasVolunteerTimeConflict(
    int volunteerId,
    DateTime dueAt, {
    int? excludeDutyId,
  }) async {
    final database = await db;
    final dayStart = DateTime(dueAt.year, dueAt.month, dueAt.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final filters = <String>[
      'volunteer_id = ?',
      'status NOT IN (?, ?, ?)',
      'due_at >= ?',
      'due_at < ?',
    ];
    final args = <Object?>[
      volunteerId,
      DutyStatus.completed.value,
      DutyStatus.missed.value,
      DutyStatus.cancelled.value,
      dayStart.toIso8601String(),
      dayEnd.toIso8601String(),
    ];
    if (excludeDutyId != null) {
      filters.add('id != ?');
      args.add(excludeDutyId);
    }
    final rows = await database.query(
      'duties',
      columns: ['id'],
      where: filters.join(' AND '),
      whereArgs: args,
    );
    return rows.isNotEmpty;
  }

  Future<void> claim({required int dutyId, required int volunteerId}) async {
    final database = await db;
    await database.transaction((txn) async {
      final volunteers = await txn.query(
        'volunteers',
        columns: ['id'],
        where: 'id = ? AND is_active = 1',
        whereArgs: [volunteerId],
      );
      if (volunteers.isEmpty) {
        throw StateError('Only an active volunteer can claim a duty.');
      }

      final count = await txn.update(
        'duties',
        {'volunteer_id': volunteerId, 'status': DutyStatus.assigned.value},
        where: 'id = ? AND status = ? AND volunteer_id IS NULL',
        whereArgs: [dutyId, DutyStatus.open.value],
      );
      if (count != 1) {
        throw StateError('This duty is no longer open for claiming.');
      }
    });
  }

  Future<void> start({required int dutyId, required int volunteerId}) async {
    final count = await (await db).update(
      'duties',
      {'status': DutyStatus.inProgress.value},
      where: 'id = ? AND volunteer_id = ? AND status = ?',
      whereArgs: [dutyId, volunteerId, DutyStatus.assigned.value],
    );
    if (count != 1) {
      throw StateError('Only the assigned volunteer can start this duty.');
    }
  }

  Future<void> markMissed(int dutyId) async {
    final count = await (await db).update(
      'duties',
      {'status': DutyStatus.missed.value},
      where: 'id = ? AND status IN (?, ?, ?)',
      whereArgs: [
        dutyId,
        DutyStatus.open.value,
        DutyStatus.assigned.value,
        DutyStatus.inProgress.value,
      ],
    );
    if (count != 1) throw StateError('This duty cannot be marked missed.');
  }

  Future<void> complete({
    required int dutyId,
    required int? animalCount,
    required DateTime completedAt,
    String? foodNotes,
    String? waterNotes,
    String? observations,
    List<SupplyUse> suppliesUsed = const [],
  }) async {
    final database = await db;
    await database.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT d.volunteer_id, d.status, s.feeding_point_id
        FROM duties d
        JOIN schedules s ON s.id = d.schedule_id
        WHERE d.id = ?
        ''',
        [dutyId],
      );
      if (rows.isEmpty) throw StateError('Duty $dutyId was not found.');

      final duty = rows.single;
      final volunteerId = duty['volunteer_id'] as int?;
      if (duty['status'] != DutyStatus.inProgress.value ||
          volunteerId == null) {
        throw StateError('Start an assigned duty before completing it.');
      }

      final historyId = await txn.insert(
        'visit_history',
        VisitHistory(
          dutyId: dutyId,
          volunteerId: volunteerId,
          feedingPointId: duty['feeding_point_id'] as int,
          completedAt: completedAt,
          animalCount: animalCount,
          foodNotes: foodNotes,
          waterNotes: waterNotes,
          observations: observations,
        ).toMap(),
      );

      final quantitiesBySupply = <int, double>{};
      for (final used in suppliesUsed) {
        if (used.quantity <= 0) {
          throw StateError('Supply usage must be greater than zero.');
        }
        quantitiesBySupply.update(
          used.supplyId,
          (quantity) => quantity + used.quantity,
          ifAbsent: () => used.quantity,
        );
      }

      for (final entry in quantitiesBySupply.entries) {
        final stockRows = await txn.query(
          'feeding_point_supplies',
          columns: ['quantity_on_hand'],
          where: 'feeding_point_id = ? AND supply_id = ?',
          whereArgs: [duty['feeding_point_id'], entry.key],
        );
        if (stockRows.isEmpty) {
          throw StateError('No stock is recorded for supply ${entry.key}.');
        }

        final available = (stockRows.single['quantity_on_hand'] as num)
            .toDouble();
        if (entry.value > available) {
          throw StateError(
            'Supply ${entry.key} usage must not exceed the recorded stock.',
          );
        }

        await txn.insert('visit_supply_uses', {
          'visit_history_id': historyId,
          'supply_id': entry.key,
          'quantity': entry.value,
        });
        await txn.update(
          'feeding_point_supplies',
          {
            'quantity_on_hand': available - entry.value,
            'updated_at': completedAt.toIso8601String(),
          },
          where: 'feeding_point_id = ? AND supply_id = ?',
          whereArgs: [duty['feeding_point_id'], entry.key],
        );
      }

      await txn.update(
        'duties',
        {
          'status': DutyStatus.completed.value,
          'completed_at': completedAt.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [dutyId],
      );
    });
  }
}
