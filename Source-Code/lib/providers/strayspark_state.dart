import 'package:flutter/foundation.dart';

import '../models/strayspark_models.dart';
import '../repositories/strayspark_repository.dart';
import '../services/strayspark_storage_service.dart';

class StraySparkState extends ChangeNotifier {
  StraySparkState({StraySparkRepository? repository})
    : this._(repository ?? StraySparkRepository());

  StraySparkState._(StraySparkRepository repository)
    : _repository = repository,
      _storage = StraySparkStorageService(database: repository.database);

  final StraySparkRepository _repository;
  final StraySparkStorageService _storage;

  List<Volunteer> _volunteers = const [];
  List<FeedingPoint> _feedingPoints = const [];
  List<Supply> _supplies = const [];
  List<PointSupplyStock> _stock = const [];
  List<FeedingSchedule> _schedules = const [];
  List<Duty> _duties = const [];
  List<VisitHistory> _visitHistory = const [];
  List<User> _users = const [];
  User? _currentUser;
  bool _isLoaded = false;

  List<Volunteer> get volunteers => List.unmodifiable(_volunteers);
  List<FeedingPoint> get feedingPoints => List.unmodifiable(_feedingPoints);
  List<Supply> get supplies => List.unmodifiable(_supplies);
  List<PointSupplyStock> get stock => List.unmodifiable(_stock);
  List<FeedingSchedule> get schedules => List.unmodifiable(_schedules);
  List<Duty> get duties => List.unmodifiable(_duties);
  List<VisitHistory> get visitHistory => List.unmodifiable(_visitHistory);
  List<User> get users => List.unmodifiable(_users);
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isCoordinator => _currentUser?.role == UserRole.coordinator;
  bool get isVolunteer => _currentUser?.role == UserRole.volunteer;
  bool get canWrite => _currentUser?.role.canWrite ?? false;
  bool get canManageUsers => _currentUser?.role.canManageUsers ?? false;
  bool get canBackupRestore => _currentUser?.role.canBackupRestore ?? false;
  bool get isLoaded => _isLoaded;

  Future<void> initialize() async {
    if (_isLoaded) return;
    await refresh();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    final results = await Future.wait<Object>([
      _repository.users.getAll(),
      _repository.volunteers.getAll(),
      _repository.feedingPoints.getAll(),
      _repository.supplies.getAll(),
      _repository.supplies.getStock(),
      _repository.schedules.getAll(),
      _repository.duties.getAll(),
      _repository.history.getAll(),
    ]);

    _users = results[0] as List<User>;
    _volunteers = results[1] as List<Volunteer>;
    _feedingPoints = results[2] as List<FeedingPoint>;
    _supplies = results[3] as List<Supply>;
    _stock = results[4] as List<PointSupplyStock>;
    _schedules = results[5] as List<FeedingSchedule>;
    _duties = results[6] as List<Duty>;
    _visitHistory = results[7] as List<VisitHistory>;

    // Seed default users if none exist
    if (_users.isEmpty) {
      await _seedDefaultUsers();
      _users = await _repository.users.getAll();
    }

    notifyListeners();
  }

  Future<int> addVolunteer(Volunteer volunteer) =>
      _mutate(() => _repository.volunteers.create(volunteer));

  Future<void> updateVolunteer(int id, Volunteer volunteer) =>
      _mutate(() => _repository.volunteers.update(id, volunteer));

  Future<void> setVolunteerActive(int id, bool isActive) =>
      _mutate(() => _repository.volunteers.setActive(id, isActive));

  Future<int> addFeedingPoint(FeedingPoint point) =>
      _mutate(() => _repository.feedingPoints.create(point));

  Future<void> updateFeedingPoint(int id, FeedingPoint point) =>
      _mutate(() => _repository.feedingPoints.update(id, point));

  Future<void> setFeedingPointActive(int id, bool isActive) =>
      _mutate(() => _repository.feedingPoints.setActive(id, isActive));

  Future<int> addSupply(Supply supply) =>
      _mutate(() => _repository.supplies.create(supply));

  Future<void> updateSupply(int id, Supply supply) =>
      _mutate(() => _repository.supplies.update(id, supply));

  Future<void> setSupplyActive(int id, bool isActive) =>
      _mutate(() => _repository.supplies.setActive(id, isActive));

  Future<void> setStock({
    required int feedingPointId,
    required int supplyId,
    required double quantityOnHand,
    required double lowStockAt,
  }) => _mutate(
    () => _repository.supplies.setStock(
      feedingPointId: feedingPointId,
      supplyId: supplyId,
      quantityOnHand: quantityOnHand,
      lowStockAt: lowStockAt,
    ),
  );

  Future<int> addSchedule(FeedingSchedule schedule) =>
      _mutate(() => _repository.schedules.create(schedule));

  Future<void> updateSchedule(int id, FeedingSchedule schedule) =>
      _mutate(() => _repository.schedules.update(id, schedule));

  Future<void> setScheduleActive(int id, bool isActive) =>
      _mutate(() => _repository.schedules.setActive(id, isActive));

  Future<int> addDuty(Duty duty) =>
      _mutate(() => _repository.duties.create(duty));

  Future<void> updateDuty(int id, Duty duty) =>
      _mutate(() => _repository.duties.update(id, duty));

  Future<void> assignVolunteerToDuty({
    required int dutyId,
    required int volunteerId,
  }) async {
    final duty = _duties.where((d) => d.id == dutyId).firstOrNull;
    if (duty == null) {
      throw StateError('Duty not found.');
    }
    final conflict = await _repository.duties.hasVolunteerTimeConflict(
      volunteerId,
      duty.dueAt,
      excludeDutyId: dutyId,
    );
    if (conflict) {
      throw StateError(
        'This volunteer already has a duty scheduled at that time.',
      );
    }
    return _mutate(
      () =>
          _repository.duties.claim(dutyId: dutyId, volunteerId: volunteerId),
    );
  }

  Future<void> claimDuty({required int dutyId, required int volunteerId}) =>
      _mutate(
        () =>
            _repository.duties.claim(dutyId: dutyId, volunteerId: volunteerId),
      );

  Future<void> startDuty({required int dutyId, required int volunteerId}) =>
      _mutate(
        () =>
            _repository.duties.start(dutyId: dutyId, volunteerId: volunteerId),
      );

  Future<void> markDutyMissed(int dutyId) =>
      _mutate(() => _repository.duties.markMissed(dutyId));

  Future<void> completeDuty({
    required int dutyId,
    required int? animalCount,
    required DateTime completedAt,
    String? foodNotes,
    String? waterNotes,
    String? observations,
    List<SupplyUse> suppliesUsed = const [],
  }) => _mutate(
    () => _repository.duties.complete(
      dutyId: dutyId,
      animalCount: animalCount,
      completedAt: completedAt,
      foodNotes: foodNotes,
      waterNotes: waterNotes,
      observations: observations,
      suppliesUsed: suppliesUsed,
    ),
  );

  Future<void> _seedDefaultUsers() async {
    await _repository.users.create(
      User(
        name: 'Admin User',
        username: 'admin',
        role: UserRole.admin,
        isActive: true,
      ),
    );
    await _repository.users.create(
      User(
        name: 'Coordinator User',
        username: 'coordinator',
        role: UserRole.coordinator,
        isActive: true,
      ),
    );
    await _repository.users.create(
      User(
        name: 'Volunteer User',
        username: 'volunteer',
        role: UserRole.volunteer,
        isActive: true,
      ),
    );
  }

  Future<void> loginAs(int userId) async {
    final user = _users.where((u) => u.id == userId).firstOrNull;
    if (user == null) {
      throw StateError('User not found.');
    }
    if (!user.isActive) {
      throw StateError('This user account is inactive.');
    }
    _currentUser = user;
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  Future<int> addUser(User user) =>
      _mutate(() => _repository.users.create(user));

  Future<void> updateUser(int id, User user) =>
      _mutate(() => _repository.users.update(id, user));

  Future<void> setUserActive(int id, bool isActive) =>
      _mutate(() => _repository.users.setActive(id, isActive));

  Future<void> deleteUser(int id) =>
      _mutate(() => _repository.users.delete(id));

  Future<String> createJsonBackup() => _storage.exportJson();

  Future<void> restoreJsonBackup(String contents) async {
    await _storage.importJson(contents);
    await refresh();
    _isLoaded = true;
  }

  Future<T> _mutate<T>(Future<T> Function() operation) async {
    final result = await operation();
    await refresh();
    return result;
  }
}
