import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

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
    final factory =
        _databaseFactoryOverride ?? sqflite.databaseFactory;
    return factory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 1,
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
        },
      ),
    );
  }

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
    await database.delete(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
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
    await executor.insert(
      _tableName,
      {
        'user_id': userId,
        'level': data['level'],
        'experience': data['experience'],
        'points': data['points'],
        'completed_quest_ids': jsonEncode(data['completedQuestIds']),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  void _validateUserId(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'Must not be empty.');
    }
  }
}
