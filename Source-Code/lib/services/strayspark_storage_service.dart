import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../database/strayspark_database.dart';

class StraySparkStorageService {
  StraySparkStorageService({StraySparkDatabase? database})
    : database = database ?? StraySparkDatabase();

  static const backupFormat = 'strayspark-json-backup';
  static const _tableOrder = [
    'users',
    'volunteers',
    'feeding_points',
    'supplies',
    'feeding_point_supplies',
    'schedules',
    'duties',
    'visit_history',
    'visit_supply_uses',
  ];
  static const _deleteOrder = [
    'visit_supply_uses',
    'visit_history',
    'duties',
    'schedules',
    'feeding_point_supplies',
    'supplies',
    'feeding_points',
    'volunteers',
    'users',
  ];
  static const _columns = <String, Set<String>>{
    'users': {
      'id',
      'name',
      'username',
      'role',
      'is_active',
      'created_at',
    },
    'volunteers': {
      'id',
      'name',
      'phone',
      'service_area',
      'availability_notes',
      'role',
      'is_active',
      'created_at',
    },
    'feeding_points': {
      'id',
      'name',
      'address',
      'latitude',
      'longitude',
      'access_notes',
      'is_active',
      'created_at',
    },
    'supplies': {'id', 'name', 'unit', 'category', 'is_active', 'created_at'},
    'feeding_point_supplies': {
      'feeding_point_id',
      'supply_id',
      'quantity_on_hand',
      'low_stock_at',
      'updated_at',
    },
    'schedules': {
      'id',
      'feeding_point_id',
      'title',
      'weekday',
      'local_time',
      'starts_on',
      'ends_on',
      'is_active',
    },
    'duties': {
      'id',
      'schedule_id',
      'volunteer_id',
      'due_at',
      'status',
      'instructions',
      'created_at',
      'completed_at',
    },
    'visit_history': {
      'id',
      'duty_id',
      'volunteer_id',
      'feeding_point_id',
      'completed_at',
      'animal_count',
      'food_notes',
      'water_notes',
      'observations',
    },
    'visit_supply_uses': {'visit_history_id', 'supply_id', 'quantity'},
  };

  final StraySparkDatabase database;

  Future<String> exportJson() async {
    final db = await database.instance;
    final tables = <String, List<Map<String, Object?>>>{};
    for (final table in _tableOrder) {
      tables[table] = await db.query(table);
    }
    return const JsonEncoder.withIndent('  ').convert({
      'format': backupFormat,
      'schemaVersion': StraySparkDatabase.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': tables,
    });
  }

  Future<void> importJson(String contents) async {
    final tables = _decodeBackup(contents);
    final db = await database.instance;
    await db.transaction((txn) async {
      for (final table in _deleteOrder) {
        await txn.delete(table);
      }
      for (final table in _tableOrder) {
        for (final row in tables[table]!) {
          await txn.insert(
            table,
            row,
            conflictAlgorithm: ConflictAlgorithm.abort,
          );
        }
      }
    });
  }

  Map<String, List<Map<String, Object?>>> _decodeBackup(String contents) {
    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }
    if (decoded['format'] != backupFormat) {
      throw const FormatException('This file is not a StraySpark backup.');
    }
    if (decoded['schemaVersion'] != StraySparkDatabase.schemaVersion) {
      throw const FormatException(
        'Unsupported StraySpark backup schema version.',
      );
    }
    final sourceTables = decoded['tables'];
    if (sourceTables is! Map<String, dynamic>) {
      throw const FormatException('Backup is missing its tables object.');
    }
    final unexpectedTables = sourceTables.keys.toSet().difference(
      _tableOrder.toSet(),
    );
    if (unexpectedTables.isNotEmpty) {
      throw FormatException(
        'Backup contains unsupported tables: ${unexpectedTables.join(', ')}.',
      );
    }

    final result = <String, List<Map<String, Object?>>>{};
    for (final table in _tableOrder) {
      final sourceRows = sourceTables[table];
      if (sourceRows is! List) {
        throw FormatException('Backup table "$table" must be a JSON array.');
      }
      final rows = <Map<String, Object?>>[];
      for (var index = 0; index < sourceRows.length; index++) {
        final sourceRow = sourceRows[index];
        if (sourceRow is! Map<String, dynamic>) {
          throw FormatException(
            'Row $index in "$table" must be a JSON object.',
          );
        }
        final row = Map<String, Object?>.from(sourceRow);
        final unexpected = row.keys.toSet().difference(_columns[table]!);
        if (unexpected.isNotEmpty) {
          throw FormatException(
            'Row $index in "$table" has unsupported columns: ${unexpected.join(', ')}.',
          );
        }
        rows.add(row);
      }
      result[table] = rows;
    }
    return result;
  }
}
