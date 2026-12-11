import 'dart:io';

import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/models/l1_t3_progress.dart';
import 'package:codenect_project/models/l1_t4_progress.dart';
import 'package:codenect_project/models/l1_t5_progress.dart';
import 'package:codenect_project/models/l2_t1_progress.dart';
import 'package:codenect_project/models/l2_t2_progress.dart';
import 'package:codenect_project/models/l2_t3_progress.dart';
import 'package:codenect_project/models/l2_t4_progress.dart';
import 'package:codenect_project/models/l2_t5_progress.dart';
import 'package:codenect_project/models/l3_t1_progress.dart';
import 'package:codenect_project/models/l3_t2_progress.dart';
import 'package:codenect_project/models/l3_t3_progress.dart';
import 'package:codenect_project/models/l3_t4_progress.dart';
import 'package:codenect_project/models/l3_t5_progress.dart';
import 'package:codenect_project/models/l3_t6_progress.dart';
import 'package:codenect_project/models/level_task_progress.dart';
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
    'SQLite persists building task progress per user and clears it',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      const progress = LevelTaskProgress(
        completed: true,
        introSeen: true,
        score: 850,
        attempts: 2,
        wrongClicks: 1,
      );

      await store.saveBuildingTask('building-player', 'L5-T1', progress);

      final restored = await store.loadBuildingTask('building-player', 'L5-T1');
      expect(restored.completed, progress.completed);
      expect(restored.introSeen, progress.introSeen);
      expect(restored.score, progress.score);
      expect(restored.attempts, progress.attempts);
      expect(restored.wrongClicks, progress.wrongClicks);
      expect(
        (await store.loadBuildingTask(
          'another-building-player',
          'L5-T1',
        )).completed,
        isFalse,
      );
      await store.clear('building-player');
      expect(
        (await store.loadBuildingTask('building-player', 'L5-T1')).completed,
        isFalse,
      );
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
    'SQLite persists all Level 2 tasks independently and clears them',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);

      const progress = L2T1Progress(
        completed: true,
        introSeen: true,
        score: 970,
        attempts: 2,
      );
      await store.saveL2T1('attendance-teacher', progress);
      const taskTwo = L2T2Progress(
        completed: true,
        introSeen: true,
        score: 900,
        attempts: 3,
      );
      await store.saveL2T2('attendance-teacher', taskTwo);
      const taskThree = L2T3Progress(
        completed: true,
        introSeen: true,
        score: 850,
        attempts: 2,
      );
      await store.saveL2T3('attendance-teacher', taskThree);
      const taskFour = L2T4Progress(
        completed: true,
        introSeen: true,
        score: 800,
        attempts: 2,
        wrongClicks: 3,
      );
      await store.saveL2T4('attendance-teacher', taskFour);
      const taskFive = L2T5Progress(
        completed: true,
        introSeen: true,
        testCompleted: true,
        score: 750,
        attempts: 2,
      );
      await store.saveL2T5('attendance-teacher', taskFive);

      final restored = await store.loadL2T1('attendance-teacher');
      expect(restored.completed, progress.completed);
      expect(restored.introSeen, progress.introSeen);
      expect(restored.score, progress.score);
      expect(restored.attempts, progress.attempts);
      final restoredTaskTwo = await store.loadL2T2('attendance-teacher');
      expect(restoredTaskTwo.completed, taskTwo.completed);
      expect(restoredTaskTwo.introSeen, taskTwo.introSeen);
      expect(restoredTaskTwo.score, taskTwo.score);
      expect(restoredTaskTwo.attempts, taskTwo.attempts);
      final restoredTaskThree = await store.loadL2T3('attendance-teacher');
      expect(restoredTaskThree.completed, taskThree.completed);
      expect(restoredTaskThree.introSeen, taskThree.introSeen);
      expect(restoredTaskThree.score, taskThree.score);
      expect(restoredTaskThree.attempts, taskThree.attempts);
      final restoredTaskFour = await store.loadL2T4('attendance-teacher');
      expect(restoredTaskFour.completed, taskFour.completed);
      expect(restoredTaskFour.introSeen, taskFour.introSeen);
      expect(restoredTaskFour.score, taskFour.score);
      expect(restoredTaskFour.attempts, taskFour.attempts);
      expect(restoredTaskFour.wrongClicks, taskFour.wrongClicks);
      final restoredTaskFive = await store.loadL2T5('attendance-teacher');
      expect(restoredTaskFive.completed, taskFive.completed);
      expect(restoredTaskFive.introSeen, taskFive.introSeen);
      expect(restoredTaskFive.testCompleted, taskFive.testCompleted);
      expect(restoredTaskFive.score, taskFive.score);
      expect(restoredTaskFive.attempts, taskFive.attempts);
      final otherTeacherTaskTwo = await store.loadL2T2('another-teacher');
      expect(otherTeacherTaskTwo.completed, isFalse);
      expect(otherTeacherTaskTwo.introSeen, isFalse);
      expect(otherTeacherTaskTwo.score, 0);
      expect(otherTeacherTaskTwo.attempts, 0);
      final otherTeacherTaskThree = await store.loadL2T3('another-teacher');
      expect(otherTeacherTaskThree.completed, isFalse);
      expect(otherTeacherTaskThree.introSeen, isFalse);
      expect(otherTeacherTaskThree.score, 0);
      expect(otherTeacherTaskThree.attempts, 0);
      final otherTeacherTaskFour = await store.loadL2T4('another-teacher');
      expect(otherTeacherTaskFour.completed, isFalse);
      expect(otherTeacherTaskFour.introSeen, isFalse);
      expect(otherTeacherTaskFour.score, 0);
      expect(otherTeacherTaskFour.attempts, 0);
      expect(otherTeacherTaskFour.wrongClicks, 0);
      final otherTeacherTaskFive = await store.loadL2T5('another-teacher');
      expect(otherTeacherTaskFive.completed, isFalse);
      expect(otherTeacherTaskFive.introSeen, isFalse);
      expect(otherTeacherTaskFive.score, 0);
      expect(otherTeacherTaskFive.attempts, 0);
      final otherTeacher = await store.loadL2T1('another-teacher');
      expect(otherTeacher.completed, isFalse);
      expect(otherTeacher.introSeen, isFalse);
      expect(otherTeacher.score, 0);
      expect(otherTeacher.attempts, 0);

      await store.clear('attendance-teacher');
      final cleared = await store.loadL2T1('attendance-teacher');
      expect(cleared.completed, isFalse);
      expect(cleared.introSeen, isFalse);
      expect(cleared.score, 0);
      expect(cleared.attempts, 0);
      final clearedTaskTwo = await store.loadL2T2('attendance-teacher');
      expect(clearedTaskTwo.completed, isFalse);
      expect(clearedTaskTwo.introSeen, isFalse);
      expect(clearedTaskTwo.score, 0);
      expect(clearedTaskTwo.attempts, 0);
      final clearedTaskThree = await store.loadL2T3('attendance-teacher');
      expect(clearedTaskThree.completed, isFalse);
      expect(clearedTaskThree.introSeen, isFalse);
      expect(clearedTaskThree.score, 0);
      expect(clearedTaskThree.attempts, 0);
      final clearedTaskFour = await store.loadL2T4('attendance-teacher');
      expect(clearedTaskFour.completed, isFalse);
      expect(clearedTaskFour.introSeen, isFalse);
      expect(clearedTaskFour.score, 0);
      expect(clearedTaskFour.attempts, 0);
      expect(clearedTaskFour.wrongClicks, 0);
      final clearedTaskFive = await store.loadL2T5('attendance-teacher');
      expect(clearedTaskFive.completed, isFalse);
      expect(clearedTaskFive.introSeen, isFalse);
      expect(clearedTaskFive.score, 0);
      expect(clearedTaskFive.attempts, 0);
    },
  );

  test(
    'upgrading a v9 database preserves L2-T1 and adds L2-T2 progress',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v9-level-two-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 9,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_two_task_progress (
              user_id TEXT PRIMARY KEY NOT NULL,
              completed INTEGER NOT NULL,
              intro_seen INTEGER NOT NULL,
              score INTEGER NOT NULL,
              attempts INTEGER NOT NULL,
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_two_task_progress', {
              'user_id': 'returning-teacher',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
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

      final preservedTaskOne = await store.loadL2T1('returning-teacher');
      expect(preservedTaskOne.completed, isTrue);
      expect(preservedTaskOne.introSeen, isTrue);
      expect(preservedTaskOne.score, 950);
      expect(preservedTaskOne.attempts, 2);
      final initialTaskTwo = await store.loadL2T2('returning-teacher');
      expect(initialTaskTwo.completed, isFalse);
      expect(initialTaskTwo.introSeen, isFalse);
      expect(initialTaskTwo.score, 0);
      expect(initialTaskTwo.attempts, 0);
      final initialTaskThree = await store.loadL2T3('returning-teacher');
      expect(initialTaskThree.completed, isFalse);
      expect(initialTaskThree.introSeen, isFalse);
      expect(initialTaskThree.score, 0);
      expect(initialTaskThree.attempts, 0);
      await store.saveL2T2(
        'returning-teacher',
        const L2T2Progress(introSeen: true, score: 850, attempts: 1),
      );
      final preservedTaskOneAfterSave = await store.loadL2T1(
        'returning-teacher',
      );
      expect(preservedTaskOneAfterSave.completed, isTrue);
      expect(preservedTaskOneAfterSave.introSeen, isTrue);
      expect(preservedTaskOneAfterSave.score, 950);
      expect(preservedTaskOneAfterSave.attempts, 2);
      final preservedTaskTwoAfterSave = await store.loadL2T2(
        'returning-teacher',
      );
      expect(preservedTaskTwoAfterSave.introSeen, isTrue);
      expect(preservedTaskTwoAfterSave.score, 850);
      expect(preservedTaskTwoAfterSave.attempts, 1);
    },
  );

  test(
    'upgrading a v10 database adds L2-T3 without losing prior tasks',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v10-level-two-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 10,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_two_task_progress (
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
            await database.insert('level_two_task_progress', {
              'user_id': 'returning-teacher',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 1,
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

      final taskOne = await store.loadL2T1('returning-teacher');
      expect(taskOne.completed, isTrue);
      expect(taskOne.score, 950);
      final taskTwo = await store.loadL2T2('returning-teacher');
      expect(taskTwo.completed, isTrue);
      expect(taskTwo.score, 900);
      final taskThree = await store.loadL2T3('returning-teacher');
      expect(taskThree.completed, isFalse);
      expect(taskThree.score, 0);
      await store.saveL2T3(
        'returning-teacher',
        const L2T3Progress(introSeen: true, score: 800, attempts: 1),
      );
      expect((await store.loadL2T1('returning-teacher')).score, 950);
      expect((await store.loadL2T2('returning-teacher')).score, 900);
    },
  );

  test(
    'upgrading a v11 database adds L2-T4 without losing prior tasks',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v11-level-two-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 11,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_two_task_progress (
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
            await database.insert('level_two_task_progress', {
              'user_id': 'returning-teacher',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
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

      final taskFour = await store.loadL2T4('returning-teacher');
      expect(taskFour.completed, isFalse);
      expect(taskFour.score, 0);
      expect(taskFour.wrongClicks, 0);
      await store.saveL2T4(
        'returning-teacher',
        const L2T4Progress(introSeen: true, score: 800, attempts: 1),
      );
      expect((await store.loadL2T1('returning-teacher')).score, 950);
      expect((await store.loadL2T2('returning-teacher')).score, 900);
      expect((await store.loadL2T3('returning-teacher')).score, 850);
    },
  );

  test(
    'upgrading a v12 database adds L2-T5 without losing prior tasks',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v12-level-two-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 12,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_two_task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_two_task_progress', {
              'user_id': 'returning-teacher',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 1,
              'task3_completed': 1,
              'task3_intro_seen': 1,
              'task3_score': 850,
              'task3_attempts': 1,
              'task4_completed': 1,
              'task4_intro_seen': 1,
              'task4_score': 800,
              'task4_attempts': 1,
              'task4_wrong_clicks': 2,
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

      final taskFive = await store.loadL2T5('returning-teacher');
      expect(taskFive.completed, isFalse);
      expect(taskFive.score, 0);
      await store.saveL2T5(
        'returning-teacher',
        const L2T5Progress(introSeen: true, score: 750, attempts: 1),
      );
      expect((await store.loadL2T1('returning-teacher')).score, 950);
      expect((await store.loadL2T2('returning-teacher')).score, 900);
      expect((await store.loadL2T3('returning-teacher')).score, 850);
      expect((await store.loadL2T4('returning-teacher')).score, 800);
      expect((await store.loadL2T4('returning-teacher')).wrongClicks, 2);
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
      final levelTwoTask = await store.loadL2T1('returning-player');
      expect(levelTwoTask.completed, isFalse);
      expect(levelTwoTask.score, 0);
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
    'upgrading a v15 clinic database preserves L3-T1 and adds L3-T2 and L3-T3',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v15-level-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 15,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_three_task_progress (
              user_id TEXT PRIMARY KEY NOT NULL,
              completed INTEGER NOT NULL,
              intro_seen INTEGER NOT NULL,
              score INTEGER NOT NULL,
              attempts INTEGER NOT NULL,
              wrong_clicks INTEGER NOT NULL DEFAULT 0,
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_three_task_progress', {
              'user_id': 'returning-clinic',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'wrong_clicks': 0,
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

      final restoredTaskOne = await store.loadL3T1('returning-clinic');
      expect(restoredTaskOne.completed, isTrue);
      expect(restoredTaskOne.introSeen, isTrue);
      expect(restoredTaskOne.score, 950);
      expect(restoredTaskOne.attempts, 2);
      final initialTaskTwo = await store.loadL3T2('returning-clinic');
      expect(initialTaskTwo.completed, isFalse);
      expect(initialTaskTwo.introSeen, isFalse);
      expect(initialTaskTwo.score, 0);
      expect(initialTaskTwo.attempts, 0);
      final initialTaskThree = await store.loadL3T3('returning-clinic');
      expect(initialTaskThree.completed, isFalse);
      expect(initialTaskThree.introSeen, isFalse);
      await store.saveL3T2(
        'returning-clinic',
        const L3T2Progress(introSeen: true),
      );
      expect((await store.loadL3T2('returning-clinic')).introSeen, isTrue);
      expect((await store.loadL3T1('returning-clinic')).completed, isTrue);
      await store.saveL3T3(
        'returning-clinic',
        const L3T3Progress(introSeen: true),
      );
      expect((await store.loadL3T3('returning-clinic')).introSeen, isTrue);
      expect((await store.loadL3T2('returning-clinic')).introSeen, isTrue);
      expect((await store.loadL3T1('returning-clinic')).completed, isTrue);
    },
  );

  test(
    'upgrading a v16 clinic database adds L3-T3 and L3-T4 without data loss',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v16-level-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 16,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_three_task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_three_task_progress', {
              'user_id': 'returning-clinic-v16',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'wrong_clicks': 0,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 1,
              'task2_wrong_clicks': 0,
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

      expect((await store.loadL3T1('returning-clinic-v16')).completed, isTrue);
      expect((await store.loadL3T2('returning-clinic-v16')).completed, isTrue);
      final initialTaskThree = await store.loadL3T3('returning-clinic-v16');
      expect(initialTaskThree.completed, isFalse);
      expect(initialTaskThree.introSeen, isFalse);
      expect(initialTaskThree.score, 0);
      expect(initialTaskThree.attempts, 0);
      const taskThree = L3T3Progress(
        completed: true,
        introSeen: true,
        score: 850,
        attempts: 2,
        wrongClicks: 1,
      );
      await store.saveL3T3('returning-clinic-v16', taskThree);
      await store.saveL3T2(
        'returning-clinic-v16',
        const L3T2Progress(completed: true, introSeen: true, score: 900),
      );
      await store.saveL3T1(
        'returning-clinic-v16',
        const L3T1Progress(completed: true, introSeen: true, score: 950),
      );
      final restoredTaskThree = await store.loadL3T3('returning-clinic-v16');
      expect(restoredTaskThree.completed, taskThree.completed);
      expect(restoredTaskThree.introSeen, taskThree.introSeen);
      expect(restoredTaskThree.score, taskThree.score);
      expect(restoredTaskThree.attempts, taskThree.attempts);
      expect(restoredTaskThree.wrongClicks, taskThree.wrongClicks);
      expect((await store.loadL3T2('returning-clinic-v16')).completed, isTrue);
      expect((await store.loadL3T1('returning-clinic-v16')).completed, isTrue);
    },
  );

  test(
    'upgrading a v17 clinic database adds L3-T4 and L3-T5 without data loss',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v17-level-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 17,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_three_task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_three_task_progress', {
              'user_id': 'returning-clinic-v17',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'wrong_clicks': 0,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 2,
              'task2_wrong_clicks': 0,
              'task3_completed': 1,
              'task3_intro_seen': 1,
              'task3_score': 850,
              'task3_attempts': 3,
              'task3_wrong_clicks': 1,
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

      expect((await store.loadL3T1('returning-clinic-v17')).completed, isTrue);
      expect((await store.loadL3T2('returning-clinic-v17')).completed, isTrue);
      expect((await store.loadL3T3('returning-clinic-v17')).completed, isTrue);
      final initialTaskFour = await store.loadL3T4('returning-clinic-v17');
      expect(initialTaskFour.completed, isFalse);
      expect(initialTaskFour.introSeen, isFalse);
      final initialTaskFive = await store.loadL3T5('returning-clinic-v17');
      expect(initialTaskFive.completed, isFalse);
      expect(initialTaskFive.introSeen, isFalse);

      const taskFour = L3T4Progress(
        completed: true,
        introSeen: true,
        score: 800,
        attempts: 2,
        wrongClicks: 1,
      );
      await store.saveL3T4('returning-clinic-v17', taskFour);
      const taskFive = L3T5Progress(
        completed: true,
        introSeen: true,
        score: 750,
        attempts: 2,
        wrongClicks: 1,
      );
      await store.saveL3T5('returning-clinic-v17', taskFive);
      await store.saveL3T3(
        'returning-clinic-v17',
        const L3T3Progress(completed: true, introSeen: true, score: 850),
      );
      await store.saveL3T2(
        'returning-clinic-v17',
        const L3T2Progress(completed: true, introSeen: true, score: 900),
      );
      await store.saveL3T1(
        'returning-clinic-v17',
        const L3T1Progress(completed: true, introSeen: true, score: 950),
      );
      final restoredTaskFour = await store.loadL3T4('returning-clinic-v17');
      expect(restoredTaskFour.completed, taskFour.completed);
      expect(restoredTaskFour.introSeen, taskFour.introSeen);
      expect(restoredTaskFour.score, taskFour.score);
      expect(restoredTaskFour.attempts, taskFour.attempts);
      expect(restoredTaskFour.wrongClicks, taskFour.wrongClicks);
      final restoredTaskFive = await store.loadL3T5('returning-clinic-v17');
      expect(restoredTaskFive.completed, taskFive.completed);
      expect(restoredTaskFive.introSeen, taskFive.introSeen);
      expect(restoredTaskFive.score, taskFive.score);
      expect(restoredTaskFive.attempts, taskFive.attempts);
      expect(restoredTaskFive.wrongClicks, taskFive.wrongClicks);
    },
  );

  test(
    'upgrading a v18 clinic database adds L3-T5 without data loss',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v18-level-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 18,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_three_task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_three_task_progress', {
              'user_id': 'returning-clinic-v18',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 2,
              'wrong_clicks': 0,
              'task2_completed': 1,
              'task2_intro_seen': 1,
              'task2_score': 900,
              'task2_attempts': 2,
              'task2_wrong_clicks': 0,
              'task3_completed': 1,
              'task3_intro_seen': 1,
              'task3_score': 850,
              'task3_attempts': 3,
              'task3_wrong_clicks': 1,
              'task4_completed': 1,
              'task4_intro_seen': 1,
              'task4_score': 800,
              'task4_attempts': 2,
              'task4_wrong_clicks': 0,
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

      expect((await store.loadL3T1('returning-clinic-v18')).completed, isTrue);
      expect((await store.loadL3T2('returning-clinic-v18')).completed, isTrue);
      expect((await store.loadL3T3('returning-clinic-v18')).completed, isTrue);
      expect((await store.loadL3T4('returning-clinic-v18')).completed, isTrue);
      final initialTaskFive = await store.loadL3T5('returning-clinic-v18');
      expect(initialTaskFive.completed, isFalse);
      expect(initialTaskFive.introSeen, isFalse);

      const taskFive = L3T5Progress(
        completed: true,
        introSeen: true,
        score: 750,
        attempts: 2,
        wrongClicks: 1,
      );
      await store.saveL3T5('returning-clinic-v18', taskFive);
      await store.saveL3T4(
        'returning-clinic-v18',
        const L3T4Progress(completed: true, introSeen: true, score: 800),
      );
      await store.saveL3T3(
        'returning-clinic-v18',
        const L3T3Progress(completed: true, introSeen: true, score: 850),
      );
      await store.saveL3T2(
        'returning-clinic-v18',
        const L3T2Progress(completed: true, introSeen: true, score: 900),
      );
      await store.saveL3T1(
        'returning-clinic-v18',
        const L3T1Progress(completed: true, introSeen: true, score: 950),
      );
      final restoredTaskFive = await store.loadL3T5('returning-clinic-v18');
      expect(restoredTaskFive.completed, taskFive.completed);
      expect(restoredTaskFive.introSeen, taskFive.introSeen);
      expect(restoredTaskFive.score, taskFive.score);
      expect(restoredTaskFive.attempts, taskFive.attempts);
      expect(restoredTaskFive.wrongClicks, taskFive.wrongClicks);
    },
  );

  test(
    'upgrading a v19 clinic database adds L3-T6 and preserves progress',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'codenect-v19-level-three-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final databasePath = p.join(directory.path, 'progress.db');
      final oldDatabase = await databaseFactoryFfi.openDatabase(
        databasePath,
        options: sqflite.OpenDatabaseOptions(
          version: 19,
          onCreate: (database, version) async {
            await database.execute('''
            CREATE TABLE level_three_task_progress (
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
              updated_at TEXT NOT NULL
            )
          ''');
            await database.insert('level_three_task_progress', {
              'user_id': 'returning-clinic-v19',
              'completed': 1,
              'intro_seen': 1,
              'score': 950,
              'attempts': 1,
              'wrong_clicks': 0,
              'task5_completed': 1,
              'task5_intro_seen': 1,
              'task5_score': 750,
              'task5_attempts': 2,
              'task5_wrong_clicks': 1,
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

      expect((await store.loadL3T1('returning-clinic-v19')).completed, isTrue);
      expect((await store.loadL3T5('returning-clinic-v19')).score, 750);
      expect((await store.loadL3T6('returning-clinic-v19')).completed, isFalse);

      const taskSix = L3T6Progress(
        completed: true,
        introSeen: true,
        testCompleted: true,
        score: 700,
        attempts: 2,
        wrongClicks: 1,
      );
      await store.saveL3T6('returning-clinic-v19', taskSix);
      await store.saveL3T1(
        'returning-clinic-v19',
        const L3T1Progress(completed: true, introSeen: true, score: 950),
      );

      final restoredTaskSix = await store.loadL3T6('returning-clinic-v19');
      expect(restoredTaskSix.completed, taskSix.completed);
      expect(restoredTaskSix.introSeen, taskSix.introSeen);
      expect(restoredTaskSix.testCompleted, taskSix.testCompleted);
      expect(restoredTaskSix.score, taskSix.score);
      expect(restoredTaskSix.attempts, taskSix.attempts);
      expect(restoredTaskSix.wrongClicks, taskSix.wrongClicks);
      expect((await store.loadL3T5('returning-clinic-v19')).score, 750);
    },
  );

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
