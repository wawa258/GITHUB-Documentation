// Checks the fixes for the failed functional test cases MTC21 (task count)
// and MTC26 (skipped tutorial gives no points).
import 'package:codenect_project/data/l10_t1_puzzle_data.dart';
import 'package:codenect_project/data/l10_t6_puzzle_data.dart';
import 'package:codenect_project/data/l3_t1_puzzle_data.dart';
import 'package:codenect_project/data/l3_t6_puzzle_data.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/student_models.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  Future<int> pointsAfter(GameFlowProgress flow) async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    await GameState(userId: 'p', store: store).saveGameFlowProgress(flow);
    return (await PlayerStatsService(store: store).load('p')).points;
  }

  test('MTC26: skipping the tutorial adds no points', () async {
    expect(
      await pointsAfter(
        const GameFlowProgress(
          tutorialCompleted: true,
          tutorialChoiceMade: true,
          tutorialSkipped: true,
        ),
      ),
      0,
    );
  });

  test('MTC25: finishing the tutorial still adds 100 points', () async {
    expect(
      await pointsAfter(
        const GameFlowProgress(
          tutorialCompleted: true,
          tutorialChoiceMade: true,
        ),
      ),
      100,
    );
  });

  test('MTC26: the admin website counts a skipped tutorial as 0', () {
    StudentSummary student(StudentStory story) => StudentSummary(
      userId: 'p',
      fullName: 'Test Player',
      characterName: 'Tester',
      section: 'BSIT 1A',
      tasks: const [],
      story: story,
    );
    expect(
      student(
        const StudentStory(tutorialCompleted: true, tutorialSkipped: true),
      ).totalScore,
      0,
    );
    expect(
      student(const StudentStory(tutorialCompleted: true)).totalScore,
      100,
    );
  });

  test('MTC21: levels with six tasks say "out of 6"', () {
    for (final data in [l3T1Puzzle, l3T6Puzzle, l10T1Puzzle, l10T6Puzzle]) {
      expect(data.levelTaskCount, 6);
    }
  });
}
