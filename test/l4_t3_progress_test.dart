import 'dart:io';

import 'package:codenect_project/models/l4_t3_progress.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('upgrading a v23 database creates persistent L4-T3 progress', () async {
    final directory = await Directory.systemTemp.createTemp('codenect-v23-l4-');
    addTearDown(() => directory.delete(recursive: true));
    final databasePath = p.join(directory.path, 'progress.db');
    final oldDatabase = await databaseFactoryFfi.openDatabase(
      databasePath,
      options: sqflite.OpenDatabaseOptions(
        version: 23,
        onCreate: (database, version) async {},
      ),
    );
    await oldDatabase.close();

    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );
    addTearDown(store.close);

    final initial = await store.loadL4T3('ms-santos-class');
    expect(initial.completed, isFalse);
    expect(initial.introSeen, isFalse);

    const progress = L4T3Progress(
      completed: true,
      introSeen: true,
      score: 910,
      attempts: 2,
      wrongClicks: 1,
    );
    await store.saveL4T3('ms-santos-class', progress);

    final restored = await store.loadL4T3('ms-santos-class');
    expect(restored.completed, progress.completed);
    expect(restored.introSeen, progress.introSeen);
    expect(restored.score, progress.score);
    expect(restored.attempts, progress.attempts);
    expect(restored.wrongClicks, progress.wrongClicks);
    expect((await store.loadL4T3('another-class')).completed, isFalse);
  });

  test('clearing progress also removes L4-T3 state', () async {
    final directory = await Directory.systemTemp.createTemp('codenect-l4-t3-');
    addTearDown(() => directory.delete(recursive: true));
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: p.join(directory.path, 'progress.db'),
    );
    addTearDown(store.close);

    await store.saveL4T3(
      'ms-santos-class',
      const L4T3Progress(completed: true),
    );
    await store.clear('ms-santos-class');
    expect((await store.loadL4T3('ms-santos-class')).completed, isFalse);
  });
}
