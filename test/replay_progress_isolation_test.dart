import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/player_journey.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  test('replay progress never changes the official admin record', () async {
    const userId = 'finished-player';
    final replayId = replayUserId(userId);
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);

    final officialGame = GameState(userId: userId, store: store);
    await officialGame.saveGameFlowProgress(
      const GameFlowProgress(tutorialCompleted: true),
    );
    await officialGame.saveL1T1(
      const L1T1Progress(completed: true, attempts: 1),
    );
    await store.saveJourney(
      userId,
      PlayerJourney(
        tilesWalked: 500,
        gameFinishedAt: DateTime.utc(2026, 12, 1),
        endingWatched: true,
      ),
    );
    final statsService = PlayerStatsService(store: store);
    final officialBefore = await statsService.load(userId);
    final adminRecordBefore = progressDocument(officialBefore);

    final officialSyncEvents = <String>[];
    final subscription = GameState.progressSaved
        .where((savedUserId) => savedUserId == userId)
        .listen(officialSyncEvents.add);
    addTearDown(subscription.cancel);

    final replayGame = GameState(userId: replayId, store: store);
    await replayGame.saveGameFlowProgress(
      const GameFlowProgress(tutorialCompleted: true),
    );
    await replayGame.saveL1T1(
      const L1T1Progress(completed: true, attempts: 5),
    );
    await replayGame.saveJourney(
      PlayerJourney(tilesWalked: 900),
    );
    await Future<void>.delayed(Duration.zero);

    final replayStats = await statsService.load(replayId);
    final officialAfter = await statsService.load(userId);
    expect(replayStats.points, isNot(officialBefore.points));
    expect(progressDocument(officialAfter), adminRecordBefore);
    expect(officialSyncEvents, isEmpty);
  });
}
