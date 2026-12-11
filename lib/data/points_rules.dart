import 'dart:math' as math;

/// How CodeNect scores a player.
///
/// - Finishing the tutorial gives [tutorialPoints], once.
/// - Finishing a level gives [levelPoints], minus [wrongAnswerPenalty] for
///   every wrong answer in that level's tasks, never below 0.
/// - A wrong answer takes its 10 points away right away: while a level is
///   being played its wrong answers already count against the total, and
///   finishing it then adds the 100. The end result is the same.
/// - The total never goes below 0.
/// - A perfect run is [maxPoints] (100 + 10 x 100 = 1,100).
///
/// Points are always worked out again from the saved progress (which tasks
/// are done and how many wrong answers each had), never added up as the
/// player plays, so the same attempt can never be counted twice.
abstract final class PointsRules {
  static const tutorialPoints = 100;
  static const levelPoints = 100;
  static const wrongAnswerPenalty = 10;
  static const levelCount = 10;
  static const maxPoints = tutorialPoints + levelCount * levelPoints;

  /// EXP for every finished task (EXP is separate from points).
  static const expPerTask = 100;

  /// Wrong answers in one task: every check that was not the right answer,
  /// plus every wrong line tapped in a find-the-bug task.
  static int wrongAnswers({
    required int attempts,
    required bool completed,
    int wrongClicks = 0,
  }) => math.max(0, attempts - (completed ? 1 : 0)) + math.max(0, wrongClicks);

  /// Points for a finished level with [wrong] wrong answers.
  static int forLevel(int wrong) =>
      math.max(0, levelPoints - wrongAnswerPenalty * wrong);

  /// What one level adds to the total: [forLevel] once it is finished;
  /// while it is being played, minus 10 per wrong answer so far (at most
  /// minus [levelPoints], so finishing it never gives less than 0).
  static int levelValue({required bool done, required int wrong}) => done
      ? forLevel(wrong)
      : -math.min(levelPoints, wrongAnswerPenalty * math.max(0, wrong).toInt());

  /// The player's points: the tutorial (if finished) and every level's
  /// [levelValue], never below 0.
  static int total({
    required bool tutorialDone,
    required Set<int> levelsDone,
    required Map<int, int> wrongByLevel,
  }) {
    final levels = {...levelsDone, ...wrongByLevel.keys};
    final sum = levels.fold(
      tutorialDone ? tutorialPoints : 0,
      (sum, level) =>
          sum +
          levelValue(
            done: levelsDone.contains(level),
            wrong: wrongByLevel[level] ?? 0,
          ),
    );
    return math.max(0, sum);
  }
}
