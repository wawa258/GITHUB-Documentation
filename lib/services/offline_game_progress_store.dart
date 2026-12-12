import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/game_flow_progress.dart';
import '../models/player_journey.dart';
import '../models/l1_t1_progress.dart';
import '../models/l1_t2_progress.dart';
import '../models/l1_t3_progress.dart';
import '../models/l1_t4_progress.dart';
import '../models/l1_t5_progress.dart';
import '../models/l2_t1_progress.dart';
import '../models/l2_t2_progress.dart';
import '../models/l2_t3_progress.dart';
import '../models/l2_t4_progress.dart';
import '../models/l2_t5_progress.dart';
import '../models/l3_t1_progress.dart';
import '../models/l3_t2_progress.dart';
import '../models/l3_t3_progress.dart';
import '../models/l3_t4_progress.dart';
import '../models/l3_t5_progress.dart';
import '../models/l3_t6_progress.dart';
import '../models/l4_t1_progress.dart';
import '../models/l4_t2_progress.dart';
import '../models/l4_t3_progress.dart';
import '../models/l4_t4_progress.dart';
import '../models/l4_t5_progress.dart';
import '../models/level_task_progress.dart';
import 'game_progress_service.dart';

/// Where a finished player's second game is saved on the phone. It is kept
/// apart from [userId]'s own progress, so playing again never lowers the
/// points, rank and levels they already earned (or what the teacher sees).
String replayUserId(String userId) => '$userId~replay';

class OfflineGameProgressStore implements GameProgressStore {
  OfflineGameProgressStore({
    sqflite.DatabaseFactory? databaseFactory,
    String? databasePath,
  }) : _databaseFactoryOverride = databaseFactory,
       _databasePathOverride = databasePath;

  static const guestUserId = '__guest__';
  static const _databaseName = 'codenect_game_progress.db';
  static const _tableName = 'game_progress';
  static const _taskTableName = 'task_progress';
  static const _levelTwoTaskTableName = 'level_two_task_progress';
  static const _levelThreeTaskTableName = 'level_three_task_progress';
  static const _levelFourTaskTableName = 'level_four_task_progress';
  static const _levelFourTask2TableName = 'level_four_task2_progress';
  static const _levelFourTask3TableName = 'level_four_task3_progress';
  static const _levelFourTask4TableName = 'level_four_task4_progress';
  static const _levelFourTask5TableName = 'level_four_task5_progress';
  static const _buildingTaskProgressTableName = 'building_task_progress';
  static const _gameFlowTableName = 'game_flow_progress';
  static const _accountTableName = 'account_cache';
  static const _activityTableName = 'activity_log';
  static const _journeyTableName = 'player_journey';
  static const _settingsTableName = 'app_settings';

  static final OfflineGameProgressStore instance = OfflineGameProgressStore();

  final sqflite.DatabaseFactory? _databaseFactoryOverride;
  final String? _databasePathOverride;
  Future<sqflite.Database>? _openingDatabase;

  Future<void> initialize() async {
    await _database;
  }

  /// Set by [close]: a closed store is not opened again by a late read.
  bool _closed = false;

  Future<sqflite.Database> get _database async {
    if (_closed) throw StateError('The game progress store is closed.');
    _openingDatabase ??= _openDatabase();
    try {
      return await _openingDatabase!;
    } catch (_) {
      _openingDatabase = null;
      rethrow;
    }
  }

  Future<sqflite.Database> _openDatabase() async {
    final useDesktopDatabase =
        !kIsWeb &&
        const {
          TargetPlatform.windows,
          TargetPlatform.linux,
          TargetPlatform.macOS,
        }.contains(defaultTargetPlatform);
    if (_databaseFactoryOverride == null) {
      if (kIsWeb) {
        sqflite.databaseFactory = databaseFactoryFfiWeb;
      } else if (useDesktopDatabase) {
        sqfliteFfiInit();
        sqflite.databaseFactory = databaseFactoryFfi;
      }
    }

    final path =
        _databasePathOverride ??
        (kIsWeb
            ? _databaseName
            : useDesktopDatabase
            ? p.join(
                (await getApplicationSupportDirectory()).path,
                _databaseName,
              )
            : p.join(await sqflite.getDatabasesPath(), _databaseName));
    final factory = _databaseFactoryOverride ?? sqflite.databaseFactory;
    return factory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 31,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE $_tableName (
              user_id TEXT PRIMARY KEY NOT NULL,
              level INTEGER NOT NULL,
              experience INTEGER NOT NULL,
              points INTEGER NOT NULL,
              completed_quest_ids TEXT NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
          await _createTaskProgressTable(database);
          await _createLevelTwoTaskProgressTable(database);
          await _createLevelThreeTaskProgressTable(database);
          await _createLevelFourTaskProgressTable(database);
          await _createLevelFourTask2ProgressTable(database);
          await _createLevelFourTask3ProgressTable(database);
          await _createLevelFourTask4ProgressTable(database);
          await _createLevelFourTask5ProgressTable(database);
          await _createBuildingTaskProgressTable(database);
          await _createGameFlowTable(database);
          await _createAccountTable(database);
          await _createActivityTable(database);
          await _createJourneyTable(database);
          await _createSettingsTable(database);
        },
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await _createTaskProgressTable(database);
          }
          if (oldVersion < 3) {
            await _createGameFlowTable(database);
          }
          if (oldVersion >= 3 && oldVersion < 4) {
            await database.execute(
              'ALTER TABLE $_gameFlowTableName ADD COLUMN '
              'intro_dialogue_seen INTEGER NOT NULL DEFAULT 1',
            );
            await database.execute(
              'ALTER TABLE $_gameFlowTableName ADD COLUMN '
              'tutorial_choice_made INTEGER NOT NULL DEFAULT 1',
            );
            await database.execute(
              'ALTER TABLE $_gameFlowTableName ADD COLUMN '
              'tutorial_skipped INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (oldVersion >= 2 && oldVersion < 5) {
            final taskTables = await database.query(
              'sqlite_master',
              columns: ['name'],
              where: 'type = ? AND name = ?',
              whereArgs: ['table', _taskTableName],
            );
            if (taskTables.isEmpty) {
              await _createTaskProgressTable(database);
            } else {
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task2_completed INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task2_intro_seen INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task2_score INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task2_attempts INTEGER NOT NULL DEFAULT 0',
              );
            }
          }
          if (oldVersion >= 2 && oldVersion < 6) {
            final taskColumns = await database.rawQuery(
              'PRAGMA table_info($_taskTableName)',
            );
            final columnNames = {
              for (final column in taskColumns) column['name'],
            };
            if (!columnNames.contains('task3_completed')) {
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task3_completed INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task3_intro_seen INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task3_score INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task3_attempts INTEGER NOT NULL DEFAULT 0',
              );
            }
          }
          if (oldVersion >= 2 && oldVersion < 7) {
            final taskColumns = await database.rawQuery(
              'PRAGMA table_info($_taskTableName)',
            );
            final columnNames = {
              for (final column in taskColumns) column['name'],
            };
            if (!columnNames.contains('task4_completed')) {
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task4_completed INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task4_intro_seen INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task4_score INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task4_attempts INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task4_wrong_clicks INTEGER NOT NULL DEFAULT 0',
              );
            }
          }
          if (oldVersion >= 2 && oldVersion < 8) {
            final taskColumns = await database.rawQuery(
              'PRAGMA table_info($_taskTableName)',
            );
            final columnNames = {
              for (final column in taskColumns) column['name'],
            };
            if (!columnNames.contains('task5_completed')) {
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task5_completed INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task5_intro_seen INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task5_score INTEGER NOT NULL DEFAULT 0',
              );
              await database.execute(
                'ALTER TABLE $_taskTableName ADD COLUMN '
                'task5_attempts INTEGER NOT NULL DEFAULT 0',
              );
            }
          }
          if (oldVersion < 9) {
            await _createLevelTwoTaskProgressTable(database);
          } else {
            if (oldVersion < 10) {
              await _addLevelTwoTask2ProgressColumns(database);
            }
            if (oldVersion < 11) {
              await _addLevelTwoTask3ProgressColumns(database);
            }
            if (oldVersion < 12) {
              await _addLevelTwoTask4ProgressColumns(database);
            }
            if (oldVersion < 13) {
              await _addLevelTwoTask5ProgressColumns(database);
            }
          }
          if (oldVersion >= 9 && oldVersion < 14) {
            await database.execute(
              'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
              'task5_test_completed INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (oldVersion < 15) {
            await _createLevelThreeTaskProgressTable(database);
          } else {
            if (oldVersion < 16) {
              await _addLevelThreeTask2ProgressColumns(database);
            }
            if (oldVersion < 17) {
              await _addLevelThreeTask3ProgressColumns(database);
            }
            if (oldVersion < 18) {
              await _addLevelThreeTask4ProgressColumns(database);
            }
            if (oldVersion < 19) {
              await _addLevelThreeTask5ProgressColumns(database);
            }
            if (oldVersion < 20) {
              await _addLevelThreeTask6ProgressColumns(database);
            }
            if (oldVersion < 21) {
              await _addLevelThreeTask6TestCompletedColumn(database);
            }
          }
          if (oldVersion < 22) {
            await _createLevelFourTaskProgressTable(database);
          }
          if (oldVersion < 23) {
            await _createLevelFourTask2ProgressTable(database);
          }
          if (oldVersion < 24) {
            await _createLevelFourTask3ProgressTable(database);
          }
          if (oldVersion < 25) {
            await _createLevelFourTask4ProgressTable(database);
          }
          if (oldVersion < 26) {
            await _createLevelFourTask5ProgressTable(database);
          }
          if (oldVersion >= 26 && oldVersion < 27) {
            await database.execute(
              'ALTER TABLE $_levelFourTask5TableName ADD COLUMN '
              'test_completed INTEGER NOT NULL DEFAULT 0',
            );
          }
          if (oldVersion < 28) {
            await _createBuildingTaskProgressTable(database);
          }
          if (oldVersion < 29) {
            await _createAccountTable(database);
          }
          if (oldVersion < 30) {
            await _createActivityTable(database);
          }
          if (oldVersion < 31) {
            await _createJourneyTable(database);
            await _createSettingsTable(database);
          }
        },
      ),
    );
  }

  static Future<void> _createTaskProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_taskTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      task2_completed INTEGER NOT NULL DEFAULT 0,
      task2_intro_seen INTEGER NOT NULL DEFAULT 0,
      task2_score INTEGER NOT NULL DEFAULT 0,
      task2_attempts INTEGER NOT NULL DEFAULT 0,
      task3_completed INTEGER NOT NULL DEFAULT 0,
      task3_intro_seen INTEGER NOT NULL DEFAULT 0,
      task3_score INTEGER NOT NULL DEFAULT 0,
      task3_attempts INTEGER NOT NULL DEFAULT 0,
      task4_completed INTEGER NOT NULL DEFAULT 0,
      task4_intro_seen INTEGER NOT NULL DEFAULT 0,
      task4_score INTEGER NOT NULL DEFAULT 0,
      task4_attempts INTEGER NOT NULL DEFAULT 0,
      task4_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task5_completed INTEGER NOT NULL DEFAULT 0,
      task5_intro_seen INTEGER NOT NULL DEFAULT 0,
      task5_score INTEGER NOT NULL DEFAULT 0,
      task5_attempts INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelTwoTaskProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelTwoTaskTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      task2_completed INTEGER NOT NULL DEFAULT 0,
      task2_intro_seen INTEGER NOT NULL DEFAULT 0,
      task2_score INTEGER NOT NULL DEFAULT 0,
      task2_attempts INTEGER NOT NULL DEFAULT 0,
      task3_completed INTEGER NOT NULL DEFAULT 0,
      task3_intro_seen INTEGER NOT NULL DEFAULT 0,
      task3_score INTEGER NOT NULL DEFAULT 0,
      task3_attempts INTEGER NOT NULL DEFAULT 0,
      task4_completed INTEGER NOT NULL DEFAULT 0,
      task4_intro_seen INTEGER NOT NULL DEFAULT 0,
      task4_score INTEGER NOT NULL DEFAULT 0,
      task4_attempts INTEGER NOT NULL DEFAULT 0,
      task4_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task5_completed INTEGER NOT NULL DEFAULT 0,
      task5_intro_seen INTEGER NOT NULL DEFAULT 0,
      task5_score INTEGER NOT NULL DEFAULT 0,
      task5_attempts INTEGER NOT NULL DEFAULT 0,
      task5_test_completed INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelThreeTaskProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelThreeTaskTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task2_completed INTEGER NOT NULL DEFAULT 0,
      task2_intro_seen INTEGER NOT NULL DEFAULT 0,
      task2_score INTEGER NOT NULL DEFAULT 0,
      task2_attempts INTEGER NOT NULL DEFAULT 0,
      task2_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task3_completed INTEGER NOT NULL DEFAULT 0,
      task3_intro_seen INTEGER NOT NULL DEFAULT 0,
      task3_score INTEGER NOT NULL DEFAULT 0,
      task3_attempts INTEGER NOT NULL DEFAULT 0,
      task3_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task4_completed INTEGER NOT NULL DEFAULT 0,
      task4_intro_seen INTEGER NOT NULL DEFAULT 0,
      task4_score INTEGER NOT NULL DEFAULT 0,
      task4_attempts INTEGER NOT NULL DEFAULT 0,
      task4_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task5_completed INTEGER NOT NULL DEFAULT 0,
      task5_intro_seen INTEGER NOT NULL DEFAULT 0,
      task5_score INTEGER NOT NULL DEFAULT 0,
      task5_attempts INTEGER NOT NULL DEFAULT 0,
      task5_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task6_completed INTEGER NOT NULL DEFAULT 0,
      task6_intro_seen INTEGER NOT NULL DEFAULT 0,
      task6_score INTEGER NOT NULL DEFAULT 0,
      task6_attempts INTEGER NOT NULL DEFAULT 0,
      task6_wrong_clicks INTEGER NOT NULL DEFAULT 0,
      task6_test_completed INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelFourTaskProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelFourTaskTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelFourTask2ProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelFourTask2TableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelFourTask3ProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelFourTask3TableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelFourTask4ProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelFourTask4TableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createLevelFourTask5ProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_levelFourTask5TableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      test_completed INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _addLevelThreeTask2ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task2_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task2_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task2_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task2_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task2_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelThreeTask3ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task3_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task3_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task3_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task3_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task3_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelThreeTask4ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task4_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task4_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task4_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task4_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task4_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelThreeTask5ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task5_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task5_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task5_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task5_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task5_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelThreeTask6ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task6_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task6_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task6_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task6_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
      'task6_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelThreeTask6TestCompletedColumn(
    sqflite.DatabaseExecutor database,
  ) => database.execute(
    'ALTER TABLE $_levelThreeTaskTableName ADD COLUMN '
    'task6_test_completed INTEGER NOT NULL DEFAULT 0',
  );

  static Future<void> _addLevelTwoTask2ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task2_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task2_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task2_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task2_attempts INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelTwoTask3ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task3_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task3_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task3_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task3_attempts INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelTwoTask4ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task4_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task4_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task4_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task4_attempts INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task4_wrong_clicks INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _addLevelTwoTask5ProgressColumns(
    sqflite.DatabaseExecutor database,
  ) async {
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task5_completed INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task5_intro_seen INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task5_score INTEGER NOT NULL DEFAULT 0',
    );
    await database.execute(
      'ALTER TABLE $_levelTwoTaskTableName ADD COLUMN '
      'task5_attempts INTEGER NOT NULL DEFAULT 0',
    );
  }

  static Future<void> _createGameFlowTable(sqflite.DatabaseExecutor database) =>
      database.execute('''
    CREATE TABLE $_gameFlowTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      tutorial_completed INTEGER NOT NULL,
      bus_video_seen INTEGER NOT NULL,
      intro_dialogue_seen INTEGER NOT NULL DEFAULT 0,
      tutorial_choice_made INTEGER NOT NULL DEFAULT 0,
      tutorial_skipped INTEGER NOT NULL DEFAULT 0,
      last_map_name TEXT,
      updated_at TEXT NOT NULL
    )
  ''');

  /// Accounts that signed in on this device: their character, so the game
  /// can start offline, and the save that was last synced with the cloud.
  static Future<void> _createAccountTable(sqflite.DatabaseExecutor database) =>
      database.execute('''
    CREATE TABLE $_accountTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      email TEXT,
      player_json TEXT,
      synced_hash TEXT,
      signed_in_at TEXT NOT NULL
    )
  ''');

  /// Important account events (sign-ins, profile changes, finished tasks):
  /// the player's activity history and notifications.
  static Future<void> _createActivityTable(sqflite.DatabaseExecutor database) =>
      database.execute('''
    CREATE TABLE $_activityTableName (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      type TEXT NOT NULL,
      title TEXT NOT NULL,
      detail TEXT NOT NULL,
      created_at TEXT NOT NULL,
      read INTEGER NOT NULL DEFAULT 0
    )
  ''');

  /// Play time, sessions, distance walked, doors, conversations and when
  /// the game was finished (see [PlayerJourney]).
  static Future<void> _createJourneyTable(sqflite.DatabaseExecutor database) =>
      database.execute('''
    CREATE TABLE $_journeyTableName (
      user_id TEXT PRIMARY KEY NOT NULL,
      play_seconds INTEGER NOT NULL DEFAULT 0,
      sessions INTEGER NOT NULL DEFAULT 0,
      tiles_walked INTEGER NOT NULL DEFAULT 0,
      doors_entered INTEGER NOT NULL DEFAULT 0,
      people_talked_to INTEGER NOT NULL DEFAULT 0,
      puzzles_opened INTEGER NOT NULL DEFAULT 0,
      last_map_name TEXT,
      first_played_at TEXT,
      last_played_at TEXT,
      game_finished_at TEXT,
      ending_watched INTEGER NOT NULL DEFAULT 0,
      updated_at TEXT NOT NULL
    )
  ''');

  /// Settings of this device (music and sound on or off). Not part of any
  /// player's save.
  static Future<void> _createSettingsTable(sqflite.DatabaseExecutor database) =>
      database.execute('''
    CREATE TABLE $_settingsTableName (
      key TEXT PRIMARY KEY NOT NULL,
      value TEXT NOT NULL
    )
  ''');

  static Future<void> _createBuildingTaskProgressTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
    CREATE TABLE $_buildingTaskProgressTableName (
      user_id TEXT NOT NULL,
      puzzle_id TEXT NOT NULL,
      completed INTEGER NOT NULL,
      intro_seen INTEGER NOT NULL,
      test_completed INTEGER NOT NULL,
      score INTEGER NOT NULL,
      attempts INTEGER NOT NULL,
      wrong_clicks INTEGER NOT NULL,
      updated_at TEXT NOT NULL,
      PRIMARY KEY (user_id, puzzle_id)
    )
  ''');

  @override
  Future<GameProgress> load(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    return _readProgress(database, userId);
  }

  @override
  Future<GameProgress> completeQuest(String userId, int questId) async {
    _validateUserId(userId);
    final database = await _database;
    return database.transaction((transaction) async {
      final current = await _readProgress(transaction, userId);
      final updated = current.completeQuest(questId);
      if (!identical(current, updated)) {
        await _writeProgress(transaction, userId, updated);
      }
      return updated;
    });
  }

  Future<void> saveSnapshot(String userId, GameProgress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction(
      (transaction) => _writeProgress(transaction, userId, progress),
    );
  }

  Future<void> clear(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      await transaction.delete(
        _tableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelFourTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelFourTask2TableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelFourTask3TableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelFourTask4TableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _levelFourTask5TableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _buildingTaskProgressTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _gameFlowTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await transaction.delete(
        _journeyTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }

  Future<L1T1Progress> loadL1T1(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _taskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L1T1Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L1-T1 progress is invalid.');
    }
    return L1T1Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL1T1(String userId, L1T1Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_taskTableName, {
        'user_id': userId,
        'completed': progress.completed ? 1 : 0,
        'intro_seen': progress.introSeen ? 1 : 0,
        'score': progress.score,
        'attempts': progress.attempts,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L1T2Progress> loadL1T2(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _taskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L1T2Progress.initial;
    final row = rows.first;
    final completed = row['task2_completed'];
    final introSeen = row['task2_intro_seen'];
    final score = row['task2_score'];
    final attempts = row['task2_attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L1-T2 progress is invalid.');
    }
    return L1T2Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL1T2(String userId, L1T2Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_taskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': progress.completed ? 1 : 0,
        'task2_intro_seen': progress.introSeen ? 1 : 0,
        'task2_score': progress.score,
        'task2_attempts': progress.attempts,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L1T3Progress> loadL1T3(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _taskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L1T3Progress.initial;
    final row = rows.first;
    final completed = row['task3_completed'];
    final introSeen = row['task3_intro_seen'];
    final score = row['task3_score'];
    final attempts = row['task3_attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L1-T3 progress is invalid.');
    }
    return L1T3Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL1T3(String userId, L1T3Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_taskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': progress.completed ? 1 : 0,
        'task3_intro_seen': progress.introSeen ? 1 : 0,
        'task3_score': progress.score,
        'task3_attempts': progress.attempts,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L1T4Progress> loadL1T4(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _taskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L1T4Progress.initial;
    final row = rows.first;
    final completed = row['task4_completed'];
    final introSeen = row['task4_intro_seen'];
    final score = row['task4_score'];
    final attempts = row['task4_attempts'];
    final wrongClicks = row['task4_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L1-T4 progress is invalid.');
    }
    return L1T4Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL1T4(String userId, L1T4Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_taskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': progress.completed ? 1 : 0,
        'task4_intro_seen': progress.introSeen ? 1 : 0,
        'task4_score': progress.score,
        'task4_attempts': progress.attempts,
        'task4_wrong_clicks': progress.wrongClicks,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L1T5Progress> loadL1T5(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _taskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L1T5Progress.initial;
    final row = rows.first;
    final completed = row['task5_completed'];
    final introSeen = row['task5_intro_seen'];
    final score = row['task5_score'];
    final attempts = row['task5_attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L1-T5 progress is invalid.');
    }
    return L1T5Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL1T5(String userId, L1T5Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _taskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_taskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': progress.completed ? 1 : 0,
        'task5_intro_seen': progress.introSeen ? 1 : 0,
        'task5_score': progress.score,
        'task5_attempts': progress.attempts,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L2T1Progress> loadL2T1(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelTwoTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L2T1Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L2-T1 progress is invalid.');
    }
    return L2T1Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL2T1(String userId, L2T1Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelTwoTaskTableName, {
        'user_id': userId,
        'completed': progress.completed ? 1 : 0,
        'intro_seen': progress.introSeen ? 1 : 0,
        'score': progress.score,
        'attempts': progress.attempts,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L2T2Progress> loadL2T2(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelTwoTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L2T2Progress.initial;
    final row = rows.first;
    final completed = row['task2_completed'];
    final introSeen = row['task2_intro_seen'];
    final score = row['task2_score'];
    final attempts = row['task2_attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L2-T2 progress is invalid.');
    }
    return L2T2Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL2T2(String userId, L2T2Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelTwoTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': progress.completed ? 1 : 0,
        'task2_intro_seen': progress.introSeen ? 1 : 0,
        'task2_score': progress.score,
        'task2_attempts': progress.attempts,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L2T3Progress> loadL2T3(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelTwoTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L2T3Progress.initial;
    final row = rows.first;
    final completed = row['task3_completed'];
    final introSeen = row['task3_intro_seen'];
    final score = row['task3_score'];
    final attempts = row['task3_attempts'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L2-T3 progress is invalid.');
    }
    return L2T3Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL2T3(String userId, L2T3Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelTwoTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': progress.completed ? 1 : 0,
        'task3_intro_seen': progress.introSeen ? 1 : 0,
        'task3_score': progress.score,
        'task3_attempts': progress.attempts,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L2T4Progress> loadL2T4(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelTwoTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L2T4Progress.initial;
    final row = rows.first;
    final completed = row['task4_completed'];
    final introSeen = row['task4_intro_seen'];
    final score = row['task4_score'];
    final attempts = row['task4_attempts'];
    final wrongClicks = row['task4_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L2-T4 progress is invalid.');
    }
    return L2T4Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL2T4(String userId, L2T4Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelTwoTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': progress.completed ? 1 : 0,
        'task4_intro_seen': progress.introSeen ? 1 : 0,
        'task4_score': progress.score,
        'task4_attempts': progress.attempts,
        'task4_wrong_clicks': progress.wrongClicks,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L2T5Progress> loadL2T5(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelTwoTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L2T5Progress.initial;
    final row = rows.first;
    final completed = row['task5_completed'];
    final introSeen = row['task5_intro_seen'];
    final score = row['task5_score'];
    final attempts = row['task5_attempts'];
    final testCompleted = row['task5_test_completed'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        testCompleted is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        (testCompleted != 0 && testCompleted != 1) ||
        score < 0 ||
        attempts < 0) {
      throw const FormatException('Stored L2-T5 progress is invalid.');
    }
    return L2T5Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      testCompleted: testCompleted == 1,
      score: score,
      attempts: attempts,
    );
  }

  Future<void> saveL2T5(String userId, L2T5Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelTwoTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelTwoTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': progress.completed ? 1 : 0,
        'task5_intro_seen': progress.introSeen ? 1 : 0,
        'task5_score': progress.score,
        'task5_attempts': progress.attempts,
        'task5_test_completed': progress.testCompleted ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T1Progress> loadL3T1(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T1Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T1 progress is invalid.');
    }
    return L3T1Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T1(String userId, L3T1Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': progress.completed ? 1 : 0,
        'intro_seen': progress.introSeen ? 1 : 0,
        'score': progress.score,
        'attempts': progress.attempts,
        'wrong_clicks': progress.wrongClicks,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task2_wrong_clicks': previous['task2_wrong_clicks'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task3_wrong_clicks': previous['task3_wrong_clicks'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'task5_wrong_clicks': previous['task5_wrong_clicks'] ?? 0,
        'task6_completed': previous['task6_completed'] ?? 0,
        'task6_intro_seen': previous['task6_intro_seen'] ?? 0,
        'task6_score': previous['task6_score'] ?? 0,
        'task6_attempts': previous['task6_attempts'] ?? 0,
        'task6_wrong_clicks': previous['task6_wrong_clicks'] ?? 0,
        'task6_test_completed': previous['task6_test_completed'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T2Progress> loadL3T2(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T2Progress.initial;
    final row = rows.first;
    final completed = row['task2_completed'];
    final introSeen = row['task2_intro_seen'];
    final score = row['task2_score'];
    final attempts = row['task2_attempts'];
    final wrongClicks = row['task2_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T2 progress is invalid.');
    }
    return L3T2Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T2(String userId, L3T2Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'wrong_clicks': previous['wrong_clicks'] ?? 0,
        'task2_completed': progress.completed ? 1 : 0,
        'task2_intro_seen': progress.introSeen ? 1 : 0,
        'task2_score': progress.score,
        'task2_attempts': progress.attempts,
        'task2_wrong_clicks': progress.wrongClicks,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task3_wrong_clicks': previous['task3_wrong_clicks'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'task5_wrong_clicks': previous['task5_wrong_clicks'] ?? 0,
        'task6_completed': previous['task6_completed'] ?? 0,
        'task6_intro_seen': previous['task6_intro_seen'] ?? 0,
        'task6_score': previous['task6_score'] ?? 0,
        'task6_attempts': previous['task6_attempts'] ?? 0,
        'task6_wrong_clicks': previous['task6_wrong_clicks'] ?? 0,
        'task6_test_completed': previous['task6_test_completed'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T3Progress> loadL3T3(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T3Progress.initial;
    final row = rows.first;
    final completed = row['task3_completed'];
    final introSeen = row['task3_intro_seen'];
    final score = row['task3_score'];
    final attempts = row['task3_attempts'];
    final wrongClicks = row['task3_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T3 progress is invalid.');
    }
    return L3T3Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T3(String userId, L3T3Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'wrong_clicks': previous['wrong_clicks'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task2_wrong_clicks': previous['task2_wrong_clicks'] ?? 0,
        'task3_completed': progress.completed ? 1 : 0,
        'task3_intro_seen': progress.introSeen ? 1 : 0,
        'task3_score': progress.score,
        'task3_attempts': progress.attempts,
        'task3_wrong_clicks': progress.wrongClicks,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'task5_wrong_clicks': previous['task5_wrong_clicks'] ?? 0,
        'task6_completed': previous['task6_completed'] ?? 0,
        'task6_intro_seen': previous['task6_intro_seen'] ?? 0,
        'task6_score': previous['task6_score'] ?? 0,
        'task6_attempts': previous['task6_attempts'] ?? 0,
        'task6_wrong_clicks': previous['task6_wrong_clicks'] ?? 0,
        'task6_test_completed': previous['task6_test_completed'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T4Progress> loadL3T4(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T4Progress.initial;
    final row = rows.first;
    final completed = row['task4_completed'];
    final introSeen = row['task4_intro_seen'];
    final score = row['task4_score'];
    final attempts = row['task4_attempts'];
    final wrongClicks = row['task4_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T4 progress is invalid.');
    }
    return L3T4Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T4(String userId, L3T4Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'wrong_clicks': previous['wrong_clicks'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task2_wrong_clicks': previous['task2_wrong_clicks'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task3_wrong_clicks': previous['task3_wrong_clicks'] ?? 0,
        'task4_completed': progress.completed ? 1 : 0,
        'task4_intro_seen': progress.introSeen ? 1 : 0,
        'task4_score': progress.score,
        'task4_attempts': progress.attempts,
        'task4_wrong_clicks': progress.wrongClicks,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'task5_wrong_clicks': previous['task5_wrong_clicks'] ?? 0,
        'task6_completed': previous['task6_completed'] ?? 0,
        'task6_intro_seen': previous['task6_intro_seen'] ?? 0,
        'task6_score': previous['task6_score'] ?? 0,
        'task6_attempts': previous['task6_attempts'] ?? 0,
        'task6_wrong_clicks': previous['task6_wrong_clicks'] ?? 0,
        'task6_test_completed': previous['task6_test_completed'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T5Progress> loadL3T5(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T5Progress.initial;
    final row = rows.first;
    final completed = row['task5_completed'];
    final introSeen = row['task5_intro_seen'];
    final score = row['task5_score'];
    final attempts = row['task5_attempts'];
    final wrongClicks = row['task5_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T5 progress is invalid.');
    }
    return L3T5Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T5(String userId, L3T5Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'wrong_clicks': previous['wrong_clicks'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task2_wrong_clicks': previous['task2_wrong_clicks'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task3_wrong_clicks': previous['task3_wrong_clicks'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': progress.completed ? 1 : 0,
        'task5_intro_seen': progress.introSeen ? 1 : 0,
        'task5_score': progress.score,
        'task5_attempts': progress.attempts,
        'task5_wrong_clicks': progress.wrongClicks,
        'task6_completed': previous['task6_completed'] ?? 0,
        'task6_intro_seen': previous['task6_intro_seen'] ?? 0,
        'task6_score': previous['task6_score'] ?? 0,
        'task6_attempts': previous['task6_attempts'] ?? 0,
        'task6_wrong_clicks': previous['task6_wrong_clicks'] ?? 0,
        'task6_test_completed': previous['task6_test_completed'] ?? 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L3T6Progress> loadL3T6(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelThreeTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L3T6Progress.initial;
    final row = rows.first;
    final completed = row['task6_completed'];
    final introSeen = row['task6_intro_seen'];
    final testCompleted = row['task6_test_completed'];
    final score = row['task6_score'];
    final attempts = row['task6_attempts'];
    final wrongClicks = row['task6_wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        testCompleted is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        (testCompleted != 0 && testCompleted != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L3-T6 progress is invalid.');
    }
    return L3T6Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      testCompleted: testCompleted == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL3T6(String userId, L3T6Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final rows = await transaction.query(
        _levelThreeTaskTableName,
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      final previous = rows.isEmpty ? const <String, Object?>{} : rows.first;
      await transaction.insert(_levelThreeTaskTableName, {
        'user_id': userId,
        'completed': previous['completed'] ?? 0,
        'intro_seen': previous['intro_seen'] ?? 0,
        'score': previous['score'] ?? 0,
        'attempts': previous['attempts'] ?? 0,
        'wrong_clicks': previous['wrong_clicks'] ?? 0,
        'task2_completed': previous['task2_completed'] ?? 0,
        'task2_intro_seen': previous['task2_intro_seen'] ?? 0,
        'task2_score': previous['task2_score'] ?? 0,
        'task2_attempts': previous['task2_attempts'] ?? 0,
        'task2_wrong_clicks': previous['task2_wrong_clicks'] ?? 0,
        'task3_completed': previous['task3_completed'] ?? 0,
        'task3_intro_seen': previous['task3_intro_seen'] ?? 0,
        'task3_score': previous['task3_score'] ?? 0,
        'task3_attempts': previous['task3_attempts'] ?? 0,
        'task3_wrong_clicks': previous['task3_wrong_clicks'] ?? 0,
        'task4_completed': previous['task4_completed'] ?? 0,
        'task4_intro_seen': previous['task4_intro_seen'] ?? 0,
        'task4_score': previous['task4_score'] ?? 0,
        'task4_attempts': previous['task4_attempts'] ?? 0,
        'task4_wrong_clicks': previous['task4_wrong_clicks'] ?? 0,
        'task5_completed': previous['task5_completed'] ?? 0,
        'task5_intro_seen': previous['task5_intro_seen'] ?? 0,
        'task5_score': previous['task5_score'] ?? 0,
        'task5_attempts': previous['task5_attempts'] ?? 0,
        'task5_wrong_clicks': previous['task5_wrong_clicks'] ?? 0,
        'task6_completed': progress.completed ? 1 : 0,
        'task6_intro_seen': progress.introSeen ? 1 : 0,
        'task6_score': progress.score,
        'task6_attempts': progress.attempts,
        'task6_wrong_clicks': progress.wrongClicks,
        'task6_test_completed': progress.testCompleted ? 1 : 0,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
  }

  Future<L4T1Progress> loadL4T1(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelFourTaskTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L4T1Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L4-T1 progress is invalid.');
    }
    return L4T1Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL4T1(String userId, L4T1Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_levelFourTaskTableName, {
      'user_id': userId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<L4T2Progress> loadL4T2(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelFourTask2TableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L4T2Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L4-T2 progress is invalid.');
    }
    return L4T2Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL4T2(String userId, L4T2Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_levelFourTask2TableName, {
      'user_id': userId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<L4T3Progress> loadL4T3(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelFourTask3TableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L4T3Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L4-T3 progress is invalid.');
    }
    return L4T3Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL4T3(String userId, L4T3Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_levelFourTask3TableName, {
      'user_id': userId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<L4T4Progress> loadL4T4(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelFourTask4TableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L4T4Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L4-T4 progress is invalid.');
    }
    return L4T4Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL4T4(String userId, L4T4Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_levelFourTask4TableName, {
      'user_id': userId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<L4T5Progress> loadL4T5(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _levelFourTask5TableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return L4T5Progress.initial;
    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final testCompleted = row['test_completed'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        testCompleted is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        (testCompleted != 0 && testCompleted != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored L4-T5 progress is invalid.');
    }
    return L4T5Progress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      testCompleted: testCompleted == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveL4T5(String userId, L4T5Progress progress) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_levelFourTask5TableName, {
      'user_id': userId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'test_completed': progress.testCompleted ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<LevelTaskProgress> loadBuildingTask(
    String userId,
    String puzzleId,
  ) async {
    _validateUserId(userId);
    _validatePuzzleId(puzzleId);
    final database = await _database;
    final rows = await database.query(
      _buildingTaskProgressTableName,
      where: 'user_id = ? AND puzzle_id = ?',
      whereArgs: [userId, puzzleId],
      limit: 1,
    );
    if (rows.isEmpty) return LevelTaskProgress.initial;

    final row = rows.first;
    final completed = row['completed'];
    final introSeen = row['intro_seen'];
    final testCompleted = row['test_completed'];
    final score = row['score'];
    final attempts = row['attempts'];
    final wrongClicks = row['wrong_clicks'];
    if (completed is! int ||
        introSeen is! int ||
        testCompleted is! int ||
        score is! int ||
        attempts is! int ||
        wrongClicks is! int ||
        (completed != 0 && completed != 1) ||
        (introSeen != 0 && introSeen != 1) ||
        (testCompleted != 0 && testCompleted != 1) ||
        score < 0 ||
        attempts < 0 ||
        wrongClicks < 0) {
      throw const FormatException('Stored building task progress is invalid.');
    }
    return LevelTaskProgress(
      completed: completed == 1,
      introSeen: introSeen == 1,
      testCompleted: testCompleted == 1,
      score: score,
      attempts: attempts,
      wrongClicks: wrongClicks,
    );
  }

  Future<void> saveBuildingTask(
    String userId,
    String puzzleId,
    LevelTaskProgress progress,
  ) async {
    _validateUserId(userId);
    _validatePuzzleId(puzzleId);
    final database = await _database;
    await database.insert(_buildingTaskProgressTableName, {
      'user_id': userId,
      'puzzle_id': puzzleId,
      'completed': progress.completed ? 1 : 0,
      'intro_seen': progress.introSeen ? 1 : 0,
      'test_completed': progress.testCompleted ? 1 : 0,
      'score': progress.score,
      'attempts': progress.attempts,
      'wrong_clicks': progress.wrongClicks,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  Future<GameFlowProgress> loadGameFlowProgress(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _gameFlowTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return GameFlowProgress.initial;

    final row = rows.first;
    final tutorialCompleted = row['tutorial_completed'];
    final busVideoSeen = row['bus_video_seen'];
    final introDialogueSeen = row['intro_dialogue_seen'];
    final tutorialChoiceMade = row['tutorial_choice_made'];
    final tutorialSkipped = row['tutorial_skipped'];
    final lastMapName = row['last_map_name'];
    if (tutorialCompleted is! int ||
        busVideoSeen is! int ||
        introDialogueSeen is! int ||
        tutorialChoiceMade is! int ||
        tutorialSkipped is! int ||
        (tutorialCompleted != 0 && tutorialCompleted != 1) ||
        (busVideoSeen != 0 && busVideoSeen != 1) ||
        (introDialogueSeen != 0 && introDialogueSeen != 1) ||
        (tutorialChoiceMade != 0 && tutorialChoiceMade != 1) ||
        (tutorialSkipped != 0 && tutorialSkipped != 1) ||
        (lastMapName != null &&
            (lastMapName is! String || lastMapName.trim().isEmpty))) {
      throw const FormatException('Stored game-flow progress is invalid.');
    }
    return GameFlowProgress(
      tutorialCompleted: tutorialCompleted == 1,
      busVideoSeen: busVideoSeen == 1,
      introDialogueSeen: introDialogueSeen == 1,
      tutorialChoiceMade: tutorialChoiceMade == 1,
      tutorialSkipped: tutorialSkipped == 1,
      lastMapName: lastMapName as String?,
    );
  }

  Future<void> saveGameFlowProgress(
    String userId,
    GameFlowProgress progress,
  ) async {
    _validateUserId(userId);
    if (progress.lastMapName != null && progress.lastMapName!.trim().isEmpty) {
      throw ArgumentError.value(
        progress.lastMapName,
        'lastMapName',
        'Must be null or a non-empty map name.',
      );
    }
    final database = await _database;
    await database.insert(_gameFlowTableName, {
      'user_id': userId,
      'tutorial_completed': progress.tutorialCompleted ? 1 : 0,
      'bus_video_seen': progress.busVideoSeen ? 1 : 0,
      'intro_dialogue_seen': progress.introDialogueSeen ? 1 : 0,
      'tutorial_choice_made': progress.tutorialChoiceMade ? 1 : 0,
      'tutorial_skipped': progress.tutorialSkipped ? 1 : 0,
      'last_map_name': progress.lastMapName,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  // ------------------------------------------------------------- journey

  Future<PlayerJourney> loadJourney(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _journeyTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return PlayerJourney.initial;
    final row = rows.first;
    int number(String key) => (row[key] as num?)?.toInt() ?? 0;
    DateTime? date(String key) {
      final value = row[key];
      return value is String ? DateTime.tryParse(value) : null;
    }

    final lastMap = row['last_map_name'];
    return PlayerJourney(
      playSeconds: number('play_seconds'),
      sessions: number('sessions'),
      tilesWalked: number('tiles_walked'),
      doorsEntered: number('doors_entered'),
      peopleTalkedTo: number('people_talked_to'),
      puzzlesOpened: number('puzzles_opened'),
      lastMapName: lastMap is String && lastMap.isNotEmpty ? lastMap : null,
      firstPlayedAt: date('first_played_at'),
      lastPlayedAt: date('last_played_at'),
      gameFinishedAt: date('game_finished_at'),
      endingWatched: number('ending_watched') == 1,
    );
  }

  Future<void> saveJourney(String userId, PlayerJourney journey) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_journeyTableName, {
      'user_id': userId,
      'play_seconds': journey.playSeconds,
      'sessions': journey.sessions,
      'tiles_walked': journey.tilesWalked,
      'doors_entered': journey.doorsEntered,
      'people_talked_to': journey.peopleTalkedTo,
      'puzzles_opened': journey.puzzlesOpened,
      'last_map_name': journey.lastMapName,
      'first_played_at': journey.firstPlayedAt?.toUtc().toIso8601String(),
      'last_played_at': journey.lastPlayedAt?.toUtc().toIso8601String(),
      'game_finished_at': journey.gameFinishedAt?.toUtc().toIso8601String(),
      'ending_watched': journey.endingWatched ? 1 : 0,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  // ------------------------------------------------------------ settings

  Future<String?> setting(String key) async {
    final database = await _database;
    final rows = await database.query(
      _settingsTableName,
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final database = await _database;
    await database.insert(_settingsTableName, {
      'key': key,
      'value': value,
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  // ------------------------------------------------------------ accounts

  /// Remembers that [userId] signed in on this device. Offline play is only
  /// offered to accounts remembered here.
  Future<void> rememberAccount(
    String userId, {
    String? email,
    Map<String, Object?>? player,
  }) async {
    _validateUserId(userId);
    final database = await _database;
    final existing = await database.query(
      _accountTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final values = <String, Object?>{
      'user_id': userId,
      'signed_in_at': DateTime.now().toUtc().toIso8601String(),
      'email': ?email,
      if (player != null) 'player_json': jsonEncode(player),
    };
    if (existing.isEmpty) {
      await database.insert(_accountTableName, values);
    } else {
      await database.update(
        _accountTableName,
        values,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    }
  }

  /// The account that signed in most recently on this device, if any.
  Future<RememberedAccount?> lastAccount() async {
    final database = await _database;
    final rows = await database.query(
      _accountTableName,
      orderBy: 'signed_in_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : RememberedAccount._fromRow(rows.single);
  }

  Future<RememberedAccount?> account(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _accountTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.isEmpty ? null : RememberedAccount._fromRow(rows.single);
  }

  /// The fingerprint of the save last synced with the cloud for [userId].
  Future<String?> syncedSaveHash(String userId) async =>
      (await account(userId))?.syncedHash;

  Future<void> setSyncedSaveHash(String userId, String hash) async {
    _validateUserId(userId);
    final database = await _database;
    final updated = await database.update(
      _accountTableName,
      {'synced_hash': hash},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (updated == 0) {
      await database.insert(_accountTableName, {
        'user_id': userId,
        'synced_hash': hash,
        'signed_in_at': DateTime.now().toUtc().toIso8601String(),
      });
    }
  }

  /// Stops offering offline play to [userId] on this device (after the
  /// player logs out), keeping the sync fingerprint. Signing in again turns
  /// it back on.
  Future<void> forgetOfflinePlayer(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    await database.update(
      _accountTableName,
      {'player_json': null},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Removes everything this device stores for [userId]: progress, the
  /// remembered account and its activity history.
  Future<void> deleteUserData(String userId) async {
    _validateUserId(userId);
    await importSave(userId, const {});
    await importSave(replayUserId(userId), const {});
    final database = await _database;
    await database.delete(
      _accountTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    await database.delete(
      _activityTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // ------------------------------------------------------------ activity

  Future<void> addActivity(
    String userId, {
    required String type,
    required String title,
    String detail = '',
    DateTime? at,
  }) async {
    _validateUserId(userId);
    final database = await _database;
    await database.insert(_activityTableName, {
      'user_id': userId,
      'type': type,
      'title': title,
      'detail': detail,
      'created_at': (at ?? DateTime.now()).toUtc().toIso8601String(),
      'read': 0,
    });
  }

  /// The newest events first.
  Future<List<ActivityRecord>> activities(
    String userId, {
    int limit = 100,
  }) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _activityTableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(ActivityRecord._fromRow).toList(growable: false);
  }

  /// Whether an event of [type] was recorded for [userId] (e.g. a teacher
  /// announcement already shown).
  Future<bool> hasActivity(String userId, String type) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.query(
      _activityTableName,
      columns: ['id'],
      where: 'user_id = ? AND type = ?',
      whereArgs: [userId, type],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> unreadActivityCount(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    final rows = await database.rawQuery(
      'SELECT COUNT(*) AS n FROM $_activityTableName '
      'WHERE user_id = ? AND read = 0',
      [userId],
    );
    return (rows.single['n'] as int?) ?? 0;
  }

  Future<void> markActivitiesRead(String userId) async {
    _validateUserId(userId);
    final database = await _database;
    await database.update(
      _activityTableName,
      {'read': 1},
      where: 'user_id = ? AND read = 0',
      whereArgs: [userId],
    );
  }

  // --------------------------------------------------------- cloud saves

  /// Tables holding a player's progress: every table with a `user_id`
  /// column except the account table.
  Future<List<String>> _progressTables(sqflite.DatabaseExecutor db) async {
    final tables = await db.query(
      'sqlite_master',
      columns: ['name'],
      where:
          "type = 'table' AND name NOT LIKE 'sqlite_%' AND name != ? "
          'AND name != ?',
      whereArgs: [_accountTableName, _activityTableName],
    );
    final names = <String>[];
    for (final row in tables) {
      final name = row['name']! as String;
      if (name == 'android_metadata') continue;
      final columns = await db.rawQuery('PRAGMA table_info("$name")');
      if (columns.any((column) => column['name'] == 'user_id')) {
        names.add(name);
      }
    }
    names.sort();
    return names;
  }

  /// Everything saved for [userId], table by table, without the user id, so
  /// it can be uploaded and restored on another device.
  Future<Map<String, List<Map<String, Object?>>>> exportSave(
    String userId,
  ) async {
    _validateUserId(userId);
    final database = await _database;
    final save = <String, List<Map<String, Object?>>>{};
    for (final table in await _progressTables(database)) {
      final rows = await database.query(
        table,
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      if (rows.isEmpty) continue;
      save[table] = [
        for (final row in rows)
          Map.fromEntries(
            row.entries.where((entry) => entry.key != 'user_id').toList()
              ..sort((a, b) => a.key.compareTo(b.key)),
          ),
      ]..sort((a, b) => jsonEncode(a).compareTo(jsonEncode(b)));
    }
    return save;
  }

  /// Replaces everything saved for [userId] with [save] (from
  /// [exportSave]). Tables or columns this version doesn't know are skipped.
  Future<void> importSave(
    String userId,
    Map<String, List<Map<String, Object?>>> save,
  ) async {
    _validateUserId(userId);
    final database = await _database;
    await database.transaction((transaction) async {
      final tables = await _progressTables(transaction);
      for (final table in tables) {
        await transaction.delete(
          table,
          where: 'user_id = ?',
          whereArgs: [userId],
        );
        final rows = save[table];
        if (rows == null) continue;
        final columns = {
          for (final column in await transaction.rawQuery(
            'PRAGMA table_info("$table")',
          ))
            column['name']! as String,
        };
        for (final row in rows) {
          await transaction.insert(table, {
            for (final entry in row.entries)
              if (columns.contains(entry.key)) entry.key: entry.value,
            'user_id': userId,
          });
        }
      }
    });
  }

  Future<void> close() async {
    _closed = true;
    final opening = _openingDatabase;
    _openingDatabase = null;
    if (opening != null) {
      await (await opening).close();
    }
  }

  Future<GameProgress> _readProgress(
    sqflite.DatabaseExecutor executor,
    String userId,
  ) async {
    final rows = await executor.query(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return GameProgress.initial;

    final row = rows.first;
    final rawQuestIds = jsonDecode(row['completed_quest_ids'] as String);
    if (rawQuestIds is! List) {
      throw const FormatException('Local quest data is invalid.');
    }
    return GameProgress.fromMap({
      'level': row['level'],
      'experience': row['experience'],
      'points': row['points'],
      'completedQuestIds': rawQuestIds,
    });
  }

  Future<void> _writeProgress(
    sqflite.DatabaseExecutor executor,
    String userId,
    GameProgress progress,
  ) async {
    final data = progress.toMap();
    await executor.insert(_tableName, {
      'user_id': userId,
      'level': data['level'],
      'experience': data['experience'],
      'points': data['points'],
      'completed_quest_ids': jsonEncode(data['completedQuestIds']),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
  }

  void _validatePuzzleId(String puzzleId) {
    if (puzzleId.trim().isEmpty) {
      throw ArgumentError.value(puzzleId, 'puzzleId', 'Must not be empty.');
    }
  }
}

/// An account that signed in on this device.
class RememberedAccount {
  const RememberedAccount({
    required this.userId,
    this.email,
    this.player,
    this.syncedHash,
  });

  factory RememberedAccount._fromRow(Map<String, Object?> row) {
    final playerJson = row['player_json'] as String?;
    final player = playerJson == null ? null : jsonDecode(playerJson);
    return RememberedAccount(
      userId: row['user_id']! as String,
      email: row['email'] as String?,
      player: player is Map<String, dynamic> ? player : null,
      syncedHash: row['synced_hash'] as String?,
    );
  }

  final String userId;
  final String? email;

  /// The character, as saved by `PlayerConfig.toJson`.
  final Map<String, dynamic>? player;

  final String? syncedHash;
}

/// One event in a player's activity history.
class ActivityRecord {
  const ActivityRecord({
    required this.type,
    required this.title,
    required this.detail,
    required this.at,
    required this.read,
  });

  factory ActivityRecord._fromRow(Map<String, Object?> row) => ActivityRecord(
    type: row['type']! as String,
    title: row['title']! as String,
    detail: row['detail']! as String,
    at: DateTime.parse(row['created_at']! as String).toLocal(),
    read: row['read'] == 1,
  );

  final String type;
  final String title;
  final String detail;
  final DateTime at;
  final bool read;
}
