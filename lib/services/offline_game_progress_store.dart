import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/game_flow_progress.dart';
import '../models/l1_t1_progress.dart';
import '../models/l1_t2_progress.dart';
import 'game_progress_service.dart';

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
  static const _gameFlowTableName = 'game_flow_progress';

  static final OfflineGameProgressStore instance = OfflineGameProgressStore();

  final sqflite.DatabaseFactory? _databaseFactoryOverride;
  final String? _databasePathOverride;
  Future<sqflite.Database>? _openingDatabase;

  Future<void> initialize() async {
    await _database;
  }

  Future<sqflite.Database> get _database async {
    _openingDatabase ??= _openDatabase();
    try {
      return await _openingDatabase!;
    } catch (_) {
      _openingDatabase = null;
      rethrow;
    }
  }

  Future<sqflite.Database> _openDatabase() async {
    if (kIsWeb && _databaseFactoryOverride == null) {
      sqflite.databaseFactory = databaseFactoryFfiWeb;
    }

    final path =
        _databasePathOverride ??
        (kIsWeb
            ? _databaseName
            : p.join(await sqflite.getDatabasesPath(), _databaseName));
    final factory = _databaseFactoryOverride ?? sqflite.databaseFactory;
    return factory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 5,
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
          await _createGameFlowTable(database);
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
      updated_at TEXT NOT NULL
    )
  ''');

  static Future<void> _createGameFlowTable(
    sqflite.DatabaseExecutor database,
  ) => database.execute('''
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
        _gameFlowTableName,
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
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    });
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

  Future<void> close() async {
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
}
