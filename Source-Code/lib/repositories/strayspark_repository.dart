import '../database/strayspark_database.dart';
import 'duty_repository.dart';
import 'feeding_point_repository.dart';
import 'schedule_repository.dart';
import 'supply_repository.dart';
import 'user_repository.dart';
import 'visit_history_repository.dart';
import 'volunteer_repository.dart';

class StraySparkRepository {
  factory StraySparkRepository({StraySparkDatabase? database}) {
    final localDatabase = database ?? StraySparkDatabase();
    return StraySparkRepository._(localDatabase);
  }

  StraySparkRepository._(StraySparkDatabase database)
    : database = database,
      volunteers = VolunteerRepository(database),
      feedingPoints = FeedingPointRepository(database),
      supplies = SupplyRepository(database),
      schedules = ScheduleRepository(database),
      duties = DutyRepository(database),
      history = VisitHistoryRepository(database),
      users = UserRepository(database);

  final StraySparkDatabase database;
  final VolunteerRepository volunteers;
  final FeedingPointRepository feedingPoints;
  final SupplyRepository supplies;
  final ScheduleRepository schedules;
  final DutyRepository duties;
  final VisitHistoryRepository history;
  final UserRepository users;
}
