import 'package:codenect_project/services/game_progress_service.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
