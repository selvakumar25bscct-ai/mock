import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/models/strayspark_models.dart';
import 'package:strayspark/repositories/strayspark_repository.dart';

void main() {
  late StraySparkDatabase database;
  late StraySparkRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    repository = StraySparkRepository(database: database);
  });

  tearDown(() => database.close());

  test(
    'volunteer repository supports filtered read, update, and delete',
    () async {
      final northId = await repository.volunteers.create(
        const Volunteer(name: 'Asha', serviceArea: 'North ward'),
      );
      final southId = await repository.volunteers.create(
        const Volunteer(name: 'Bala', serviceArea: 'South ward'),
      );

      expect(
        (await repository.volunteers.getAll(search: 'north')).single.id,
        northId,
      );
      await repository.volunteers.update(
        northId,
        const Volunteer(name: 'Asha Devi', serviceArea: 'North ward'),
      );
      await repository.volunteers.setActive(northId, false);
      expect(
        (await repository.volunteers.getAll(activeOnly: true)).single.id,
        southId,
      );
      expect(
        (await repository.volunteers.getAll(activeOnly: false)).single.name,
        'Asha Devi',
      );

      await repository.volunteers.delete(southId);
      expect(await repository.volunteers.getById(southId), isNull);
    },
  );

  test(
    'schedule, duty, and low-stock queries filter by their relations',
    () async {
      final volunteerId = await repository.volunteers.create(
        const Volunteer(name: 'Mina'),
      );
      final pointId = await repository.feedingPoints.create(
        const FeedingPoint(name: 'Lake gate', address: 'Lake road'),
      );
      final otherPointId = await repository.feedingPoints.create(
        const FeedingPoint(name: 'Temple corner', address: 'Temple street'),
      );
      final foodId = await repository.supplies.create(
        const Supply(name: 'Dry food', unit: 'kg'),
      );
      await repository.supplies.setStock(
        feedingPointId: pointId,
        supplyId: foodId,
        quantityOnHand: 1,
        lowStockAt: 2,
      );
      final scheduleId = await repository.schedules.create(
        FeedingSchedule(
          feedingPointId: pointId,
          title: 'Monday feeding',
          weekday: DateTime.monday,
          localTime: '09:00',
          startsOn: DateTime(2026, 1, 1),
        ),
      );
      await repository.schedules.create(
        FeedingSchedule(
          feedingPointId: otherPointId,
          title: 'Tuesday feeding',
          weekday: DateTime.tuesday,
          localTime: '10:00',
          startsOn: DateTime(2026, 1, 1),
          isActive: false,
        ),
      );
      final dutyId = await repository.duties.create(
        Duty(
          scheduleId: scheduleId,
          volunteerId: volunteerId,
          dueAt: DateTime(2026, 1, 5, 9),
          status: DutyStatus.assigned,
        ),
      );

      expect(
        (await repository.schedules.getAll(
          feedingPointId: pointId,
          weekday: DateTime.monday,
          activeOnly: true,
        )).single.id,
        scheduleId,
      );
      expect(
        (await repository.supplies.getStock(lowOnly: true)).single.supplyId,
        foodId,
      );
      expect(
        (await repository.duties.getAll(
          volunteerId: volunteerId,
          status: DutyStatus.assigned,
          dueFrom: DateTime(2026, 1, 5),
          dueThrough: DateTime(2026, 1, 5, 23, 59),
        )).single.id,
        dutyId,
      );

      await repository.supplies.removeStock(
        feedingPointId: pointId,
        supplyId: foodId,
      );
      expect(await repository.supplies.getStock(), isEmpty);
    },
  );
}
