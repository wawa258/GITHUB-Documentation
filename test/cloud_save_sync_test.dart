import 'dart:io';

import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/services/cloud_save_sync_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The cloud, kept in memory. [online] false makes every call fail like a
/// phone without internet.
class FakeCloud implements CloudSaveRemote {
  final Map<String, CloudSave> saves = {};
  bool online = true;
  int uploads = 0;

  @override
  Future<CloudSave?> fetch(String userId) async {
    if (!online) throw StateError('offline');
    return saves[userId];
  }

  @override
  Future<void> upload(String userId, CloudSave save) async {
    if (!online) throw StateError('offline');
    uploads++;
    saves[userId] = save;
  }
}

final _phoneDirectory = Directory.systemTemp.createTempSync('codenect_sync');
var _phoneCount = 0;

/// A separate phone: its own SQLite file.
OfflineGameProgressStore phone() => OfflineGameProgressStore(
  databaseFactory: databaseFactoryFfi,
  databasePath: p.join(_phoneDirectory.path, 'phone${_phoneCount++}.db'),
);

void main() {
  setUpAll(sqfliteFfiInit);
  tearDownAll(() => _phoneDirectory.deleteSync(recursive: true));
  const uid = 'player-1';
  const l1Done = L1T1Progress(
    completed: true,
    introSeen: true,
    score: 970,
    attempts: 2,
  );

  test(
    'the phone remembers accounts that signed in, for offline play',
    () async {
      final store = phone();
      addTearDown(store.close);

      expect(await store.lastAccount(), isNull);
      await store.rememberAccount(uid, email: 'a@b.c');
      expect((await store.lastAccount())!.player, isNull);

      await store.rememberAccount(uid, player: {'name': 'Jun', 'gender': 0});
      final account = (await store.lastAccount())!;
      expect(account.userId, uid);
      expect(account.email, 'a@b.c');
      expect(account.player!['name'], 'Jun');
    },
  );

  test('a save exports and imports every table for one player', () async {
    final first = phone();
    addTearDown(first.close);
    await first.saveL1T1(uid, l1Done);
    await first.saveGameFlowProgress(
      uid,
      const GameFlowProgress(tutorialCompleted: true, lastMapName: 'town'),
    );
    await first.saveL1T1('someone-else', l1Done);
    final save = await first.exportSave(uid);
    expect(save.keys, containsAll(['task_progress', 'game_flow_progress']));
    expect(
      save.values
          .expand((rows) => rows)
          .every((r) => !r.containsKey('user_id')),
      isTrue,
    );

    final second = phone();
    addTearDown(second.close);
    await second.importSave(uid, save);
    expect((await second.loadL1T1(uid)).score, 970);
    expect((await second.loadGameFlowProgress(uid)).tutorialCompleted, isTrue);
    expect(await second.exportSave(uid), save);
  });

  test('offline progress stays on the phone and uploads once online', () async {
    final store = phone();
    addTearDown(store.close);
    final cloud = FakeCloud()..online = false;
    final sync = CloudSaveSyncService(store: store, remote: cloud);

    await store.saveL1T1(uid, l1Done);
    expect(await sync.sync(uid), CloudSyncOutcome.offline);
    expect(cloud.saves, isEmpty);
    expect((await store.loadL1T1(uid)).score, 970);

    cloud.online = true;
    expect(await sync.sync(uid), CloudSyncOutcome.uploaded);
    expect(cloud.saves[uid], isNotNull);

    // Nothing new: nothing is sent again.
    expect(await sync.sync(uid), CloudSyncOutcome.unchanged);
    expect(cloud.uploads, 1);
  });

  test('signing in on a new phone restores the cloud save', () async {
    final cloud = FakeCloud();
    final oldPhone = phone();
    addTearDown(oldPhone.close);
    await oldPhone.saveL1T1(uid, l1Done);
    await CloudSaveSyncService(store: oldPhone, remote: cloud).sync(uid);

    final newPhone = phone();
    addTearDown(newPhone.close);
    final outcome = await CloudSaveSyncService(
      store: newPhone,
      remote: cloud,
    ).sync(uid);
    expect(outcome, CloudSyncOutcome.downloaded);
    expect((await newPhone.loadL1T1(uid)).completed, isTrue);
  });

  test(
    'progress from another phone comes down when this one has none new',
    () async {
      final cloud = FakeCloud();
      final phoneA = phone();
      final phoneB = phone();
      addTearDown(phoneA.close);
      addTearDown(phoneB.close);
      final syncA = CloudSaveSyncService(store: phoneA, remote: cloud);
      final syncB = CloudSaveSyncService(store: phoneB, remote: cloud);

      await phoneA.saveL1T1(uid, l1Done);
      await syncA.sync(uid);
      await syncB.sync(uid);

      // Played more on phone B.
      await phoneB.saveGameFlowProgress(
        uid,
        const GameFlowProgress(tutorialCompleted: true),
      );
      expect(await syncB.sync(uid), CloudSyncOutcome.uploaded);

      // Phone A had nothing new, so it takes phone B's save.
      expect(await syncA.sync(uid), CloudSyncOutcome.downloaded);
      expect(
        (await phoneA.loadGameFlowProgress(uid)).tutorialCompleted,
        isTrue,
      );
    },
  );

  test('when both phones changed, the phone being played wins', () async {
    final cloud = FakeCloud();
    final phoneA = phone();
    final phoneB = phone();
    addTearDown(phoneA.close);
    addTearDown(phoneB.close);
    final syncA = CloudSaveSyncService(store: phoneA, remote: cloud);
    final syncB = CloudSaveSyncService(store: phoneB, remote: cloud);
    await syncA.sync(uid);
    await syncB.sync(uid);

    await phoneA.saveL1T1(uid, l1Done);
    await syncA.sync(uid);
    await phoneB.saveGameFlowProgress(
      uid,
      const GameFlowProgress(tutorialCompleted: true),
    );
    expect(await syncB.sync(uid), CloudSyncOutcome.uploaded);
    expect((await phoneB.loadGameFlowProgress(uid)).tutorialCompleted, isTrue);
  });

  test('fingerprints are stable and change with the save', () {
    expect(saveFingerprint('{"a":1}'), saveFingerprint('{"a":1}'));
    expect(saveFingerprint('{"a":1}'), isNot(saveFingerprint('{"a":2}')));
  });
}
