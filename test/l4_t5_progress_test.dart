import 'dart:io';

import 'package:codenect_project/models/l4_t5_progress.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('upgrading a v25 database creates persistent L4-T5 progress', () async {
    final directory = await Directory.systemTemp.createTemp('codenect-v25-l4-');
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = p.join(directory.path, 'progress.db');
    final oldDatabase = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: sqflite.OpenDatabaseOptions(
        version: 25,
        onCreate: (database, version) async {},
      ),
    );
    await oldDatabase.close();

    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    addTearDown(store.close);

    final initial = await store.loadL4T5('ms-santos-class');
    expect(initial.completed, isFalse);
    expect(initial.introSeen, isFalse);

    const progress = L4T5Progress(
      completed: true,
      introSeen: true,
      testCompleted: true,
      score: 880,
      attempts: 2,
      wrongClicks: 1,
    );
    await store.saveL4T5('ms-santos-class', progress);

    final restored = await store.loadL4T5('ms-santos-class');
    expect(restored.completed, progress.completed);
    expect(restored.introSeen, progress.introSeen);
    expect(restored.testCompleted, progress.testCompleted);
    expect(restored.score, progress.score);
    expect(restored.attempts, progress.attempts);
    expect(restored.wrongClicks, progress.wrongClicks);
    expect((await store.loadL4T5('another-class')).completed, isFalse);
  });

  test('upgrading v26 adds persisted L4-T5 final-test completion', () async {
    final directory = await Directory.systemTemp.createTemp('codenect-v26-l4-');
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = p.join(directory.path, 'progress.db');
    final oldDatabase = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: sqflite.OpenDatabaseOptions(
        version: 26,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE level_four_task5_progress (
              user_id TEXT PRIMARY KEY NOT NULL,
              completed INTEGER NOT NULL,
              intro_seen INTEGER NOT NULL,
              score INTEGER NOT NULL,
              attempts INTEGER NOT NULL,
              wrong_clicks INTEGER NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    await oldDatabase.insert('level_four_task5_progress', {
      'user_id': 'ms-santos-class',
      'completed': 1,
      'intro_seen': 1,
      'score': 880,
      'attempts': 2,
      'wrong_clicks': 1,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
    await oldDatabase.close();

    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    addTearDown(store.close);

    final existingProgress = await store.loadL4T5('ms-santos-class');
    expect(existingProgress.completed, isTrue);
    expect(existingProgress.testCompleted, isFalse);

    await store.saveL4T5(
      'ms-santos-class',
      existingProgress.copyWith(testCompleted: true),
    );
    expect((await store.loadL4T5('ms-santos-class')).testCompleted, isTrue);
  });

  test('clearing progress also removes L4-T5 state', () async {
    final directory = await Directory.systemTemp.createTemp('codenect-l4-t5-');
    addTearDown(() => directory.delete(recursive: true));
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: p.join(directory.path, 'progress.db'),
    );
    addTearDown(store.close);

    await store.saveL4T5(
      'ms-santos-class',
      const L4T5Progress(completed: true),
    );
    await store.clear('ms-santos-class');
    expect((await store.loadL4T5('ms-santos-class')).completed, isFalse);
  });
}
