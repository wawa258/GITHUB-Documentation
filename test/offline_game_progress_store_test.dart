import 'dart:io';

import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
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
      expect(await store.loadL1T1('another-player'), L1T1Progress.initial);
      expect(await store.loadL1T2('another-player'), L1T2Progress.initial);

      await store.clear('mia-player');
      expect(await store.loadL1T1('mia-player'), L1T1Progress.initial);
      expect(await store.loadL1T2('mia-player'), L1T2Progress.initial);
    },
  );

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

      expect(restored.introDialogueSeen, isTrue);
      expect(restored.tutorialChoiceMade, isTrue);
      expect(restored.tutorialSkipped, isFalse);
      expect(restored.lastMapName, 'room');
    },
  );
}
