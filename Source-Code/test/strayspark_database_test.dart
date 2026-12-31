import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:strayspark/database/strayspark_database.dart';
import 'package:strayspark/models/strayspark_models.dart';
import 'package:strayspark/providers/strayspark_state.dart';
import 'package:strayspark/repositories/strayspark_repository.dart';

void main() {
  late StraySparkDatabase database;
  late StraySparkState state;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = StraySparkDatabase(databasePath: inMemoryDatabasePath);
    state = StraySparkState(
      repository: StraySparkRepository(database: database),
    );
  });

  tearDown(() async {
    state.dispose();
    await database.close();
  });

  test(
    'visit completion writes history and deducts point stock atomically',
    () async {
      await state.initialize();
      final volunteerId = await state.addVolunteer(
        const Volunteer(name: 'Asha', serviceArea: 'North ward'),
      );
      final pointId = await state.addFeedingPoint(
        const FeedingPoint(name: 'Park colony', address: 'North park gate'),
      );
      final supplyId = await state.addSupply(
        const Supply(name: 'Dry food', unit: 'kg'),
      );
      await state.setStock(
        feedingPointId: pointId,
        supplyId: supplyId,
        quantityOnHand: 10,
        lowStockAt: 2,
      );
      final scheduleId = await state.addSchedule(
        FeedingSchedule(
          feedingPointId: pointId,
          title: 'Morning round',
          weekday: DateTime.monday,
          localTime: '09:00',
          startsOn: DateTime(2026, 1, 1),
        ),
      );
      final dutyId = await state.addDuty(
        Duty(scheduleId: scheduleId, dueAt: DateTime(2026, 1, 5, 9)),
      );

      await state.claimDuty(dutyId: dutyId, volunteerId: volunteerId);
      await state.startDuty(dutyId: dutyId, volunteerId: volunteerId);
      await expectLater(
        state.completeDuty(
          dutyId: dutyId,
          animalCount: 4,
          completedAt: DateTime(2026, 1, 5, 9, 20),
          suppliesUsed: [SupplyUse(supplyId: supplyId, quantity: 12)],
        ),
        throwsA(isA<StateError>()),
      );

      expect(state.duties.single.status, DutyStatus.inProgress);
      expect(state.visitHistory, isEmpty);
      expect(state.stock.single.quantityOnHand, 10);

      await state.completeDuty(
        dutyId: dutyId,
        animalCount: 4,
        completedAt: DateTime(2026, 1, 5, 9, 20),
        foodNotes: 'Dry food served',
        suppliesUsed: [SupplyUse(supplyId: supplyId, quantity: 2.5)],
      );

      expect(state.duties.single.status, DutyStatus.completed);
      expect(state.visitHistory.single.volunteerId, volunteerId);
      expect(state.visitHistory.single.feedingPointId, pointId);
      expect(state.visitHistory.single.animalCount, 4);
      expect(state.stock.single.quantityOnHand, 7.5);
    },
  );

  test('a duty can only be claimed once', () async {
    await state.initialize();
    final firstVolunteerId = await state.addVolunteer(
      const Volunteer(name: 'Volunteer One'),
    );
    final secondVolunteerId = await state.addVolunteer(
      const Volunteer(name: 'Volunteer Two'),
    );
    final pointId = await state.addFeedingPoint(
      const FeedingPoint(name: 'Market corner', address: 'Market street'),
    );
    final scheduleId = await state.addSchedule(
      FeedingSchedule(
        feedingPointId: pointId,
        title: 'Evening round',
        weekday: DateTime.friday,
        localTime: '18:00',
        startsOn: DateTime(2026, 1, 1),
      ),
    );
    final dutyId = await state.addDuty(
      Duty(scheduleId: scheduleId, dueAt: DateTime(2026, 1, 2, 18)),
    );

    await state.claimDuty(dutyId: dutyId, volunteerId: firstVolunteerId);
    await expectLater(
      state.claimDuty(dutyId: dutyId, volunteerId: secondVolunteerId),
      throwsA(isA<StateError>()),
    );

    expect(state.duties.single.volunteerId, firstVolunteerId);
    expect(state.duties.single.status, DutyStatus.assigned);
  });

  test('foreign keys reject a schedule without a feeding point', () async {
    await state.initialize();

    await expectLater(
      state.addSchedule(
        FeedingSchedule(
          feedingPointId: 404,
          title: 'Orphan schedule',
          weekday: DateTime.sunday,
          localTime: '08:00',
          startsOn: DateTime(2026, 1, 1),
        ),
      ),
      throwsA(isA<DatabaseException>()),
    );

    expect(state.schedules, isEmpty);
  });
}
