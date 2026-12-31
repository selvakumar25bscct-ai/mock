import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class StraySparkDatabase {
  StraySparkDatabase({this.databasePath});

  static const databaseName = 'strayspark.db';
  static const schemaVersion = 2;

  final String? databasePath;
  Future<Database>? _opening;
  Database? _database;

  Future<Database> get instance => _opening ??= _open();

  Future<Database> _open() async {
    final resolvedPath =
        databasePath ?? path.join(await getDatabasesPath(), databaseName);
    final database = await openDatabase(
      resolvedPath,
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgradeSchema,
    );
    _database = database;
    return database;
  }

  Future<void> close() async {
    final database = _database;
    if (database == null) return;
    await database.close();
    _database = null;
    _opening = null;
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE volunteers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        phone TEXT,
        service_area TEXT,
        availability_notes TEXT,
        role INTEGER NOT NULL DEFAULT 2 CHECK (role IN (0, 1, 2)),
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE feeding_points (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        address TEXT NOT NULL CHECK (length(trim(address)) > 0),
        latitude REAL,
        longitude REAL,
        access_notes TEXT,
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CHECK (
          (latitude IS NULL AND longitude IS NULL) OR
          (latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180)
        )
      )
    ''');
    await db.execute('''
      CREATE TABLE supplies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        unit TEXT NOT NULL CHECK (length(trim(unit)) > 0),
        category TEXT NOT NULL DEFAULT 'food',
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute('''
      CREATE TABLE feeding_point_supplies (
        feeding_point_id INTEGER NOT NULL,
        supply_id INTEGER NOT NULL,
        quantity_on_hand REAL NOT NULL DEFAULT 0 CHECK (quantity_on_hand >= 0),
        low_stock_at REAL NOT NULL DEFAULT 0 CHECK (low_stock_at >= 0),
        updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY (feeding_point_id, supply_id),
        FOREIGN KEY (feeding_point_id) REFERENCES feeding_points(id) ON DELETE RESTRICT,
        FOREIGN KEY (supply_id) REFERENCES supplies(id) ON DELETE RESTRICT
      )
    ''');
    await db.execute('''
      CREATE TABLE schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        feeding_point_id INTEGER NOT NULL,
        title TEXT NOT NULL CHECK (length(trim(title)) > 0),
        weekday INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 7),
        local_time TEXT NOT NULL,
        starts_on TEXT NOT NULL,
        ends_on TEXT,
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        FOREIGN KEY (feeding_point_id) REFERENCES feeding_points(id) ON DELETE RESTRICT,
        CHECK (ends_on IS NULL OR ends_on >= starts_on)
      )
    ''');
    await db.execute('''
      CREATE TABLE duties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        schedule_id INTEGER NOT NULL,
        volunteer_id INTEGER,
        due_at TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'open'
          CHECK (status IN ('open', 'assigned', 'in_progress', 'completed', 'missed', 'cancelled')),
        instructions TEXT,
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
        completed_at TEXT,
        UNIQUE (schedule_id, due_at),
        FOREIGN KEY (schedule_id) REFERENCES schedules(id) ON DELETE RESTRICT,
        FOREIGN KEY (volunteer_id) REFERENCES volunteers(id) ON DELETE RESTRICT,
        CHECK (status NOT IN ('assigned', 'in_progress', 'completed') OR volunteer_id IS NOT NULL)
      )
    ''');
    await db.execute('''
      CREATE TABLE visit_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        duty_id INTEGER NOT NULL UNIQUE,
        volunteer_id INTEGER NOT NULL,
        feeding_point_id INTEGER NOT NULL,
        completed_at TEXT NOT NULL,
        animal_count INTEGER CHECK (animal_count IS NULL OR animal_count >= 0),
        food_notes TEXT,
        water_notes TEXT,
        observations TEXT,
        FOREIGN KEY (duty_id) REFERENCES duties(id) ON DELETE RESTRICT,
        FOREIGN KEY (volunteer_id) REFERENCES volunteers(id) ON DELETE RESTRICT,
        FOREIGN KEY (feeding_point_id) REFERENCES feeding_points(id) ON DELETE RESTRICT
      )
    ''');
    await db.execute('''
      CREATE TABLE visit_supply_uses (
        visit_history_id INTEGER NOT NULL,
        supply_id INTEGER NOT NULL,
        quantity REAL NOT NULL CHECK (quantity > 0),
        PRIMARY KEY (visit_history_id, supply_id),
        FOREIGN KEY (visit_history_id) REFERENCES visit_history(id) ON DELETE RESTRICT,
        FOREIGN KEY (supply_id) REFERENCES supplies(id) ON DELETE RESTRICT
      )
    ''');
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL CHECK (length(trim(name)) > 0),
        username TEXT NOT NULL UNIQUE CHECK (length(trim(username)) > 0),
        role INTEGER NOT NULL DEFAULT 2 CHECK (role IN (0, 1, 2)),
        is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
        created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_schedules_point_weekday ON schedules(feeding_point_id, weekday)',
    );
    await db.execute(
      'CREATE INDEX idx_duties_status_due_at ON duties(status, due_at)',
    );
    await db.execute(
      'CREATE INDEX idx_duties_volunteer_due_at ON duties(volunteer_id, due_at)',
    );
    await db.execute(
      'CREATE INDEX idx_visit_history_completed_at ON visit_history(completed_at)',
    );
  }

  Future<void> _upgradeSchema(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL CHECK (length(trim(name)) > 0),
          username TEXT NOT NULL UNIQUE CHECK (length(trim(username)) > 0),
          role INTEGER NOT NULL DEFAULT 2 CHECK (role IN (0, 1, 2)),
          is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
          created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
      ''');
      await db.execute('''
        ALTER TABLE volunteers ADD COLUMN role INTEGER NOT NULL DEFAULT 2
      ''');
    }
  }
}
