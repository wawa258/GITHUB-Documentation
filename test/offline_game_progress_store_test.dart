import 'dart:io';

import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/models/l1_t3_progress.dart';
import 'package:codenect_project/models/l1_t4_progress.dart';
import 'package:codenect_project/models/l1_t5_progress.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test(
    'SQLite keeps offline progress persistent and separated by user',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);

      expect(
        await store.load(OfflineGameProgressStore.guestUserId),
        isA<GameProgress>(),
      );

      final updated = await store.completeQuest(
        OfflineGameProgressStore.guestUserId,
        0,
      );
      final duplicate = await store.completeQuest(
        OfflineGameProgressStore.guestUserId,
        0,
      );
      final restored = await store.load(OfflineGameProgressStore.guestUserId);
      final otherUser = await store.load('another-user');

      expect(updated.experience, 25);
      expect(restored.points, 10);
      expect(restored.completedQuestIds, contains(0));
      expect(duplicate.experience, 25);
      expect(otherUser.isEmpty, isTrue);
    },
  );

  test(
    'SQLite persists L1-T1 state separately and clears it with user data',
    () async {
      final directory = await Directory.systemTemp.createTemp('codenect-l1t1-');
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      var store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
      );
      addTearDown(store.close);

      const progress = L1T1Progress(
        completed: true,
        introSeen: true,
        score: 970,
        attempts: 2,
      );
      await store.saveL1T1('mia-player', progress);
      await store.saveL1T2(
        'mia-player',
        const L1T2Progress(
          completed: true,
          introSeen: true,
          score: 850,
          attempts: 3,
        ),
      );
      await store.saveL1T3(
        'mia-player',
        const L1T3Progress(
          completed: true,
          introSeen: true,
          score: 760,
          attempts: 4,
        ),
      );
      await store.saveL1T4(
        'mia-player',
        const L1T4Progress(
          completed: true,
          introSeen: true,
          score: 998,
          attempts: 1,
          wrongClicks: 2,
        ),
      );
      await store.saveL1T5(
        'mia-player',
        const L1T5Progress(
          completed: true,
          introSeen: true,
          score: 1000,
          attempts: 1,
        ),
      );
      await store.close();
      store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
      );
      addTearDown(store.close);

      final restored = await store.loadL1T1('mia-player');
      expect(restored.completed, isTrue);
      expect(restored.introSeen, isTrue);
      expect(restored.score, 970);
      expect(restored.attempts, 2);
      final taskTwo = await store.loadL1T2('mia-player');
      expect(taskTwo.completed, isTrue);
      expect(taskTwo.introSeen, isTrue);
      expect(taskTwo.score, 850);
      expect(taskTwo.attempts, 3);
      final taskThree = await store.loadL1T3('mia-player');
      expect(taskThree.completed, isTrue);
      expect(taskThree.introSeen, isTrue);
      expect(taskThree.score, 760);
      expect(taskThree.attempts, 4);
      final taskFour = await store.loadL1T4('mia-player');
      expect(taskFour.completed, isTrue);
      expect(taskFour.introSeen, isTrue);
      expect(taskFour.score, 998);
      expect(taskFour.attempts, 1);
      expect(taskFour.wrongClicks, 2);
      final taskFive = await store.loadL1T5('mia-player');
      expect(taskFive.completed, isTrue);
      expect(taskFive.introSeen, isTrue);
      expect(taskFive.score, 1000);
      expect(taskFive.attempts, 1);
      expect(await store.loadL1T1('another-player'), L1T1Progress.initial);
      expect(await store.loadL1T2('another-player'), L1T2Progress.initial);
      expect(await store.loadL1T3('another-player'), L1T3Progress.initial);
      expect(await store.loadL1T4('another-player'), L1T4Progress.initial);
      expect(await store.loadL1T5('another-player'), L1T5Progress.initial);

      await store.clear('mia-player');
      expect(await store.loadL1T1('mia-player'), L1T1Progress.initial);
      expect(await store.loadL1T2('mia-player'), L1T2Progress.initial);
      expect(await store.loadL1T3('mia-player'), L1T3Progress.initial);
      expect(await store.loadL1T4('mia-player'), L1T4Progress.initial);
      expect(await store.loadL1T5('mia-player'), L1T5Progress.initial);
    },
  );

  test(
    'upgrading a v6 task database adds persistent L1-T4 and L1-T5 progress',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v6-task-progress-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 6,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('task_progress', {
              'user_id': 'returning-player',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 1,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 1,
              'task3_completed': 1,
              'task3_intro_seen': 1,
              'task3_score': 850,
              'task3_attempts': 1,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            });
          },
        ),
      );
      await oldDatabase.close();

      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
      );
      addTearDown(store.close);

      final newTask = await store.loadL1T4('returning-player');
      expect(newTask.completed, isFalse);
      expect(newTask.introSeen, isFalse);
      expect(newTask.score, 0);
      expect(newTask.wrongClicks, 0);
      expect((await store.loadL1T3('returning-player')).score, 850);
      final newTaskFive = await store.loadL1T5('returning-player');
      expect(newTaskFive.completed, isFalse);
      expect(newTaskFive.score, 0);
      await store.saveL1T4(
        'returning-player',
        const L1T4Progress(introSeen: true, wrongClicks: 3),
      );
      expect((await store.loadL1T4('returning-player')).wrongClicks, 3);
      await store.saveL1T5(
        'returning-player',
        const L1T5Progress(introSeen: true, score: 990),
      );
      expect((await store.loadL1T5('returning-player')).score, 990);
      expect((await store.loadL1T3('returning-player')).score, 850);
    },
  );

  test('desktop offline progress survives reopening the store', () async {
    final previousPlatform = debugDefaultTargetPlatformOverride;
    final directory = await Directory.systemTemp.createTemp(
      'codenect-desktop-progress-',
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    var store = OfflineGameProgressStore(
      databasePath: p.join(directory.path, 'progress.db'),
    );
    try {
      const progress = L1T1Progress(
        completed: true,
        introSeen: true,
        score: 1000,
        attempts: 1,
      );
      await store.saveL1T1('offline-player', progress);
      await store.close();

      store = OfflineGameProgressStore(
        databasePath: p.join(directory.path, 'progress.db'),
      );
      final restored = await store.loadL1T1('offline-player');
      expect(restored.completed, progress.completed);
      expect(restored.introSeen, progress.introSeen);
      expect(restored.score, progress.score);
      expect(restored.attempts, progress.attempts);
    } finally {
      await store.close();
      debugDefaultTargetPlatformOverride = previousPlatform;
      sqflite.databaseFactory = databaseFactoryFfi;
      await directory.delete(recursive: true);
    }
  });

  test('SQLite persists early-game flow flags and the last map', () async {
    final directory = await Directory.systemTemp.createTemp(
      'codenect-game-flow-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = p.join(directory.path, 'progress.db');
    var store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    addTearDown(store.close);

    await store.saveGameFlowProgress(
      'flow-player',
      const GameFlowProgress(
        tutorialCompleted: true,
        busVideoSeen: true,
        introDialogueSeen: true,
        tutorialChoiceMade: true,
        tutorialSkipped: true,
        lastMapName: 'town',
      ),
    );
    await store.close();
    store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    addTearDown(store.close);

    final restored = await store.loadGameFlowProgress('flow-player');
    expect(restored.tutorialCompleted, isTrue);
    expect(restored.busVideoSeen, isTrue);
    expect(restored.introDialogueSeen, isTrue);
    expect(restored.tutorialChoiceMade, isTrue);
    expect(restored.tutorialSkipped, isTrue);
    expect(restored.lastMapName, 'town');
  });

  test(
    'upgrading a v3 flow database avoids replaying intro or choice',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v3-flow-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 3,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE game_flow_progress (
              user_id TEXT PRIMARY KEY NOT NULL,
              tutorial_completed INTEGER NOT NULL,
              bus_video_seen INTEGER NOT NULL,
              last_map_name TEXT,
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('game_flow_progress', {
              'user_id': 'returning-player',
              'tutorial_completed': 0,
              'bus_video_seen': 0,
              'last_map_name': 'room',
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            });
          },
        ),
      );
      await oldDatabase.close();

      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
      );
      addTearDown(store.close);
      final restored = await store.loadGameFlowProgress('returning-player');
      final taskThree = await store.loadL1T3('returning-player');

      expect(restored.introDialogueSeen, isTrue);
      expect(restored.tutorialChoiceMade, isTrue);
      expect(restored.tutorialSkipped, isFalse);
      expect(restored.lastMapName, 'room');
      expect(taskThree, L1T3Progress.initial);
    },
  );
}
