import 'puzzle_progress.dart';

class L3T6Progress implements PuzzleProgress<L3T6Progress> {
  const L3T6Progress({
    this.completed = false,
    this.introSeen = false,
    this.testCompleted = false,
    this.score = 0,
    this.attempts = 0,
    this.wrongClicks = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0),
       assert(wrongClicks >= 0);

  static const initial = L3T6Progress();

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
  L3T6Progress copyWith({
    bool? completed,
    bool? introSeen,
    bool? testCompleted,
    int? score,
    int? attempts,
    int? wrongClicks,
  }) => L3T6Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    testCompleted: testCompleted ?? this.testCompleted,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
    wrongClicks: wrongClicks ?? this.wrongClicks,
  );
}
