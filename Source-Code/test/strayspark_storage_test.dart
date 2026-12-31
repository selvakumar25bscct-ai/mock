import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/models/strayspark_models.dart';
import 'package:strayspark/repositories/strayspark_repository.dart';
import 'package:strayspark/services/strayspark_storage_service.dart';

void main() {
  late StraySparkDatabase database;
  late StraySparkRepository repository;
  late StraySparkStorageService storage;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    repository = StraySparkRepository(database: database);
    storage = StraySparkStorageService(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'JSON backup restores relationships and replaces existing records',
    () async {
      final volunteerId = await repository.volunteers.create(
        const Volunteer(name: 'Backup volunteer'),
      );
      final pointId = await repository.feedingPoints.create(
        const FeedingPoint(name: 'Backup point', address: 'Garden entrance'),
      );
      final supplyId = await repository.supplies.create(
        const Supply(name: 'Food', unit: 'kg'),
      );
      await repository.supplies.setStock(
        feedingPointId: pointId,
        supplyId: supplyId,
        quantityOnHand: 5,
        lowStockAt: 1,
      );
      final scheduleId = await repository.schedules.create(
        FeedingSchedule(
          feedingPointId: pointId,
          title: 'Morning',
          weekday: DateTime.monday,
          localTime: '08:00',
          startsOn: DateTime(2026, 1, 1),
        ),
      );
      final dutyId = await repository.duties.create(
        Duty(
          scheduleId: scheduleId,
          volunteerId: volunteerId,
          dueAt: DateTime(2026, 1, 5, 8),
          status: DutyStatus.assigned,
        ),
      );
      await repository.duties.start(dutyId: dutyId, volunteerId: volunteerId);
      await repository.duties.complete(
        dutyId: dutyId,
        animalCount: 2,
        completedAt: DateTime(2026, 1, 5, 8, 15),
        suppliesUsed: [SupplyUse(supplyId: supplyId, quantity: 1)],
      );

      final backup = await storage.exportJson();
      await repository.volunteers.create(const Volunteer(name: 'Local only'));
      await storage.importJson(backup);

      expect((await repository.volunteers.getAll()).map((item) => item.name), [
        'Backup volunteer',
      ]);
      expect(
        (await repository.schedules.getAll()).single.feedingPointId,
        pointId,
      );
      expect(
        (await repository.duties.getAll()).single.status,
        DutyStatus.completed,
      );
      expect(
        (await repository.history.getAll()).single.volunteerId,
        volunteerId,
      );
      expect((await repository.supplies.getStock()).single.quantityOnHand, 4);
      expect((await repository.history.getSupplyUses(1)).single.quantity, 1);
    },
  );

  test('failed relational restore rolls back the replacement', () async {
    await repository.volunteers.create(const Volunteer(name: 'Keep this row'));
    final backup =
        jsonDecode(await storage.exportJson()) as Map<String, dynamic>;
    final tables = backup['tables'] as Map<String, dynamic>;
    tables['schedules'] = [
      {
        'id': 42,
        'feeding_point_id': 404,
        'title': 'Orphan',
        'weekday': DateTime.monday,
        'local_time': '09:00',
        'starts_on': '2026-01-01',
        'ends_on': null,
        'is_active': 1,
      },
    ];

    await expectLater(
      storage.importJson(jsonEncode(backup)),
      throwsA(isA<DatabaseException>()),
    );

    expect((await repository.volunteers.getAll()).map((item) => item.name), [
      'Keep this row',
    ]);
  });

  test('invalid backup format leaves local records unchanged', () async {
    await repository.volunteers.create(const Volunteer(name: 'Keep this row'));

    await expectLater(
      storage.importJson('{"format":"unrelated"}'),
      throwsA(isA<FormatException>()),
    );

    expect((await repository.volunteers.getAll()).map((item) => item.name), [
      'Keep this row',
    ]);
  });
}
