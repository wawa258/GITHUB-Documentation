import 'package:codenect_project/data/points_rules.dart';
import 'package:codenect_project/models/student_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('points', () {
    test('a perfect run is 1,100: tutorial 100 + 10 levels x 100', () {
      expect(PointsRules.maxPoints, 1100);
      expect(
        PointsRules.total(
          tutorialDone: true,
          levelsDone: {for (var level = 1; level <= 10; level++) level},
          wrongByLevel: const {},
        ),
        1100,
      );
    });

    test('the tutorial gives 100 only when finished', () {
      expect(
        PointsRules.total(
          tutorialDone: false,
          levelsDone: const {},
          wrongByLevel: const {},
        ),
        0,
      );
      expect(
        PointsRules.total(
          tutorialDone: true,
          levelsDone: const {},
          wrongByLevel: const {},
        ),
        100,
      );
    });

    test('each wrong answer takes 10 from its level, never below 0', () {
      expect(PointsRules.forLevel(0), 100);
      expect(PointsRules.forLevel(3), 70);
      expect(PointsRules.forLevel(10), 0);
      expect(PointsRules.forLevel(25), 0);
    });

    test('a wrong answer takes 10 points away right away', () {
      // Tutorial done (100), playing level 1 with 2 wrong answers: 80.
      expect(
        PointsRules.total(
          tutorialDone: true,
          levelsDone: const {},
          wrongByLevel: const {1: 2},
        ),
        80,
      );
      // Finishing level 1 then adds its 100: the same as 100 + (100 - 20).
      expect(
        PointsRules.total(
          tutorialDone: true,
          levelsDone: const {1},
          wrongByLevel: const {1: 2},
        ),
        180,
      );
      expect(PointsRules.levelValue(done: false, wrong: 3), -30);
      expect(PointsRules.levelValue(done: true, wrong: 3), 70);
    });

    test('points never go below 0', () {
      expect(
        PointsRules.total(
          tutorialDone: false,
          levelsDone: const {},
          wrongByLevel: const {1: 4},
        ),
        0,
      );
      // A level never takes more than its own 100.
      expect(PointsRules.levelValue(done: false, wrong: 25), -100);
      expect(
        PointsRules.total(
          tutorialDone: true,
          levelsDone: const {1},
          wrongByLevel: const {1: 1, 2: 30},
        ),
        90,
      );
    });

    test('wrong answers are the failed checks plus wrong bug lines', () {
      expect(PointsRules.wrongAnswers(attempts: 1, completed: true), 0);
      expect(PointsRules.wrongAnswers(attempts: 4, completed: true), 3);
      expect(PointsRules.wrongAnswers(attempts: 2, completed: false), 2);
      expect(
        PointsRules.wrongAnswers(attempts: 2, completed: true, wrongClicks: 3),
        4,
      );
      expect(PointsRules.wrongAnswers(attempts: 0, completed: true), 0);
    });
  });

  group('leaderboard', () {
    LeaderboardEntry entry(
      String name,
      int points, {
      int wrong = 0,
      DateTime? at,
    }) => LeaderboardEntry(
      userId: name,
      characterName: name,
      section: '',
      points: points,
      level: 1,
      tasksDone: 0,
      wrongAnswers: wrong,
      pointsReachedAt: at,
    );

    test('most points first; ties go to fewer wrong answers, then first', () {
      final ranked = LeaderboardEntry.ranked([
        entry('late', 300, wrong: 1, at: DateTime(2026, 3, 2)),
        entry('top', 500, wrong: 9),
        entry('early', 300, wrong: 1, at: DateTime(2026, 3, 1)),
        entry('careful', 300, wrong: 0, at: DateTime(2026, 3, 9)),
        entry('low', 100),
      ]);
      expect(ranked.map((e) => e.userId), [
        'top',
        'careful',
        'early',
        'late',
        'low',
      ]);
    });

    test('the tie-break fields go to and come back from Firestore', () {
      final at = DateTime.fromMillisecondsSinceEpoch(1760000000000);
      final back = LeaderboardEntry.fromMap(
        'ana',
        entry('ana', 200, wrong: 4, at: at).toMap(),
      );
      expect(back.wrongAnswers, 4);
      expect(back.pointsReachedAt, at);
    });
  });
}
