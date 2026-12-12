import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/player_journey.dart';
import 'package:codenect_project/services/player_stats_service.dart';
import 'package:codenect_project/services/progress_cloud_service.dart';
import 'package:codenect_project/services/progress_report_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a fresh phone cannot replace a more advanced cloud record', () {
    final cloudStats = PlayerStats(
      levelsDone: const {1, 2},
      rows: const [
        ReportRow(
          level: 1,
          task: 1,
          place: "Mia's Room",
          status: TaskStatus.done,
          score: 100,
          attempts: 1,
        ),
      ],
      journey: PlayerJourney(
        sessions: 3,
        playSeconds: 2400,
        gameFinishedAt: null,
      ),
      flow: const GameFlowProgress(
        tutorialCompleted: true,
        lastMapName: 'town',
      ),
    );

    expect(
      cloudProgressIsAheadOfLocal(
        PlayerStats.empty,
        Map<String, dynamic>.from(progressDocument(cloudStats)),
      ),
      isTrue,
    );
  });

  test('an empty cloud record does not block a new player', () {
    expect(
      cloudProgressIsAheadOfLocal(
        PlayerStats.empty,
        Map<String, dynamic>.from(progressDocument(PlayerStats.empty)),
      ),
      isFalse,
    );
  });

  test('matching local progress can still sync normally', () {
    final stats = PlayerStats(
      levelsDone: const {1},
      rows: const [
        ReportRow(
          level: 1,
          task: 1,
          place: "Mia's Room",
          status: TaskStatus.done,
          score: 100,
          attempts: 1,
        ),
      ],
      flow: const GameFlowProgress(tutorialCompleted: true),
    );

    expect(
      cloudProgressIsAheadOfLocal(
        stats,
        Map<String, dynamic>.from(progressDocument(stats)),
      ),
      isFalse,
    );
  });
}
