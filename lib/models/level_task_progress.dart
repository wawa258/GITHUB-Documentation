import 'puzzle_progress.dart';

class LevelTaskProgress implements PuzzleProgress<LevelTaskProgress> {
  const LevelTaskProgress({
    this.completed = false,
    this.introSeen = false,
    this.testCompleted = false,
    this.score = 0,
    this.attempts = 0,
    this.wrongClicks = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0),
       assert(wrongClicks >= 0);

  static const initial = LevelTaskProgress();

  @override
  final bool completed;
  final bool introSeen;
  final bool testCompleted;
  @override
  final int score;
  @override
  final int attempts;
  @override
  final int wrongClicks;

  @override
  LevelTaskProgress copyWith({
    bool? completed,
    bool? introSeen,
    bool? testCompleted,
    int? score,
    int? attempts,
    int? wrongClicks,
  }) => LevelTaskProgress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    testCompleted: testCompleted ?? this.testCompleted,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
    wrongClicks: wrongClicks ?? this.wrongClicks,
  );
}
