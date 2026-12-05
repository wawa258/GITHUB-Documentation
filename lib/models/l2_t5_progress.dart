import 'puzzle_progress.dart';

class L2T5Progress implements PuzzleProgress<L2T5Progress> {
  const L2T5Progress({
    this.completed = false,
    this.introSeen = false,
    this.testCompleted = false,
    this.score = 0,
    this.attempts = 0,
    this.wrongClicks = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0),
       assert(wrongClicks >= 0);

  static const initial = L2T5Progress();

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
  L2T5Progress copyWith({
    bool? completed,
    bool? introSeen,
    bool? testCompleted,
    int? score,
    int? attempts,
    int? wrongClicks,
  }) => L2T5Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    testCompleted: testCompleted ?? this.testCompleted,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
    wrongClicks: wrongClicks ?? this.wrongClicks,
  );
}
