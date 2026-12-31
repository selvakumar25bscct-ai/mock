enum DutyStatus {
  open,
  assigned,
  inProgress,
  completed,
  missed,
  cancelled;

  String get value => switch (this) {
    DutyStatus.open => 'open',
    DutyStatus.assigned => 'assigned',
    DutyStatus.inProgress => 'in_progress',
    DutyStatus.completed => 'completed',
    DutyStatus.missed => 'missed',
    DutyStatus.cancelled => 'cancelled',
  };

  static DutyStatus fromValue(String value) => switch (value) {
    'open' => DutyStatus.open,
    'assigned' => DutyStatus.assigned,
    'in_progress' => DutyStatus.inProgress,
    'completed' => DutyStatus.completed,
    'missed' => DutyStatus.missed,
    'cancelled' => DutyStatus.cancelled,
    _ => throw FormatException('Unknown duty status: $value'),
  };
}

class Volunteer {
  const Volunteer({
    this.id,
    required this.name,
    this.phone,
    this.serviceArea,
    this.availabilityNotes,
    this.role = UserRole.volunteer,
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String? phone;
  final String? serviceArea;
  final String? availabilityNotes;
  final UserRole role;
  final bool isActive;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name.trim(),
    'phone': phone,
    'service_area': serviceArea,
    'availability_notes': availabilityNotes,
    'role': role.index,
    'is_active': isActive ? 1 : 0,
  };

  factory Volunteer.fromMap(Map<String, Object?> map) => Volunteer(
    id: map['id'] as int,
    name: map['name'] as String,
    phone: map['phone'] as String?,
    serviceArea: map['service_area'] as String?,
    availabilityNotes: map['availability_notes'] as String?,
    role: UserRole.values[map['role'] as int],
    isActive: map['is_active'] == 1,
  );
}

class FeedingPoint {
  const FeedingPoint({
    this.id,
    required this.name,
    required this.address,
    this.latitude,
    this.longitude,
    this.accessNotes,
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String address;
  final double? latitude;
  final double? longitude;
  final String? accessNotes;
  final bool isActive;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name.trim(),
    'address': address.trim(),
    'latitude': latitude,
    'longitude': longitude,
    'access_notes': accessNotes,
    'is_active': isActive ? 1 : 0,
  };

  factory FeedingPoint.fromMap(Map<String, Object?> map) => FeedingPoint(
    id: map['id'] as int,
    name: map['name'] as String,
    address: map['address'] as String,
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
    accessNotes: map['access_notes'] as String?,
    isActive: map['is_active'] == 1,
  );
}

class Supply {
  const Supply({
    this.id,
    required this.name,
    required this.unit,
    this.category = 'food',
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String unit;
  final String category;
  final bool isActive;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name.trim(),
    'unit': unit.trim(),
    'category': category,
    'is_active': isActive ? 1 : 0,
  };

  factory Supply.fromMap(Map<String, Object?> map) => Supply(
    id: map['id'] as int,
    name: map['name'] as String,
    unit: map['unit'] as String,
    category: map['category'] as String,
    isActive: map['is_active'] == 1,
  );
}

class PointSupplyStock {
  const PointSupplyStock({
    required this.feedingPointId,
    required this.supplyId,
    required this.feedingPointName,
    required this.supplyName,
    required this.unit,
    required this.quantityOnHand,
    required this.lowStockAt,
  });

  final int feedingPointId;
  final int supplyId;
  final String feedingPointName;
  final String supplyName;
  final String unit;
  final double quantityOnHand;
  final double lowStockAt;

  factory PointSupplyStock.fromMap(Map<String, Object?> map) =>
      PointSupplyStock(
        feedingPointId: map['feeding_point_id'] as int,
        supplyId: map['supply_id'] as int,
        feedingPointName: map['feeding_point_name'] as String,
        supplyName: map['supply_name'] as String,
        unit: map['unit'] as String,
        quantityOnHand: (map['quantity_on_hand'] as num).toDouble(),
        lowStockAt: (map['low_stock_at'] as num).toDouble(),
      );
}

class FeedingSchedule {
  const FeedingSchedule({
    this.id,
    required this.feedingPointId,
    required this.title,
    required this.weekday,
    required this.localTime,
    required this.startsOn,
    this.endsOn,
    this.isActive = true,
  });

  final int? id;
  final int feedingPointId;
  final String title;
  final int weekday;
  final String localTime;
  final DateTime startsOn;
  final DateTime? endsOn;
  final bool isActive;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'feeding_point_id': feedingPointId,
    'title': title.trim(),
    'weekday': weekday,
    'local_time': localTime,
    'starts_on': _dateOnly(startsOn),
    'ends_on': endsOn == null ? null : _dateOnly(endsOn!),
    'is_active': isActive ? 1 : 0,
  };

  factory FeedingSchedule.fromMap(Map<String, Object?> map) => FeedingSchedule(
    id: map['id'] as int,
    feedingPointId: map['feeding_point_id'] as int,
    title: map['title'] as String,
    weekday: map['weekday'] as int,
    localTime: map['local_time'] as String,
    startsOn: DateTime.parse(map['starts_on'] as String),
    endsOn: map['ends_on'] == null
        ? null
        : DateTime.parse(map['ends_on'] as String),
    isActive: map['is_active'] == 1,
  );
}

class Duty {
  const Duty({
    this.id,
    required this.scheduleId,
    this.volunteerId,
    required this.dueAt,
    this.status = DutyStatus.open,
    this.instructions,
    this.completedAt,
  });

  final int? id;
  final int scheduleId;
  final int? volunteerId;
  final DateTime dueAt;
  final DutyStatus status;
  final String? instructions;
  final DateTime? completedAt;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'schedule_id': scheduleId,
    'volunteer_id': volunteerId,
    'due_at': dueAt.toIso8601String(),
    'status': status.value,
    'instructions': instructions,
    'completed_at': completedAt?.toIso8601String(),
  };

  factory Duty.fromMap(Map<String, Object?> map) => Duty(
    id: map['id'] as int,
    scheduleId: map['schedule_id'] as int,
    volunteerId: map['volunteer_id'] as int?,
    dueAt: DateTime.parse(map['due_at'] as String),
    status: DutyStatus.fromValue(map['status'] as String),
    instructions: map['instructions'] as String?,
    completedAt: map['completed_at'] == null
        ? null
        : DateTime.parse(map['completed_at'] as String),
  );
}

class VisitHistory {
  const VisitHistory({
    this.id,
    required this.dutyId,
    required this.volunteerId,
    required this.feedingPointId,
    required this.completedAt,
    this.animalCount,
    this.foodNotes,
    this.waterNotes,
    this.observations,
  });

  final int? id;
  final int dutyId;
  final int volunteerId;
  final int feedingPointId;
  final DateTime completedAt;
  final int? animalCount;
  final String? foodNotes;
  final String? waterNotes;
  final String? observations;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'duty_id': dutyId,
    'volunteer_id': volunteerId,
    'feeding_point_id': feedingPointId,
    'completed_at': completedAt.toIso8601String(),
    'animal_count': animalCount,
    'food_notes': foodNotes,
    'water_notes': waterNotes,
    'observations': observations,
  };

  factory VisitHistory.fromMap(Map<String, Object?> map) => VisitHistory(
    id: map['id'] as int,
    dutyId: map['duty_id'] as int,
    volunteerId: map['volunteer_id'] as int,
    feedingPointId: map['feeding_point_id'] as int,
    completedAt: DateTime.parse(map['completed_at'] as String),
    animalCount: map['animal_count'] as int?,
    foodNotes: map['food_notes'] as String?,
    waterNotes: map['water_notes'] as String?,
    observations: map['observations'] as String?,
  );
}

class SupplyUse {
  const SupplyUse({required this.supplyId, required this.quantity});

  final int supplyId;
  final double quantity;
}

class VisitSupplyUse {
  const VisitSupplyUse({
    required this.visitHistoryId,
    required this.supplyId,
    required this.supplyName,
    required this.unit,
    required this.quantity,
  });

  final int visitHistoryId;
  final int supplyId;
  final String supplyName;
  final String unit;
  final double quantity;

  factory VisitSupplyUse.fromMap(Map<String, Object?> map) => VisitSupplyUse(
    visitHistoryId: map['visit_history_id'] as int,
    supplyId: map['supply_id'] as int,
    supplyName: map['supply_name'] as String,
    unit: map['unit'] as String,
    quantity: (map['quantity'] as num).toDouble(),
  );
}

String _dateOnly(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// User roles for role-based access control in StraySpark.
enum UserRole {
  admin,
  coordinator,
  volunteer;

  /// Human-readable display name for the role.
  String get displayName => switch (this) {
    UserRole.admin => 'Administrator',
    UserRole.coordinator => 'Coordinator',
    UserRole.volunteer => 'Volunteer',
  };

  /// Short description of what the role can do.
  String get description => switch (this) {
    UserRole.admin => 'Full access to all features and data.',
    UserRole.coordinator => 'Manage volunteers, points, schedules, supplies, and duties.',
    UserRole.volunteer => 'View points and duties, mark duties complete.',
  };

  /// Whether this role can create, edit, and delete records.
  bool get canWrite => this != UserRole.volunteer;

  /// Whether this role can manage users and perform backups.
  bool get canManageUsers => this == UserRole.admin;

  /// Whether this role can access backup/restore.
  bool get canBackupRestore => this == UserRole.admin;
}

/// Application user with role-based access control.
class User {
  const User({
    this.id,
    required this.name,
    required this.username,
    required this.role,
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String username;
  final UserRole role;
  final bool isActive;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name.trim(),
    'username': username.trim(),
    'role': role.index,
    'is_active': isActive ? 1 : 0,
  };

  factory User.fromMap(Map<String, Object?> map) => User(
    id: map['id'] as int,
    name: map['name'] as String,
    username: map['username'] as String,
    role: UserRole.values[map['role'] as int],
    isActive: map['is_active'] == 1,
  );
}

