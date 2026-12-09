import 'puzzle_progress.dart';

class L10T3Progress implements PuzzleProgress<L10T3Progress> {
  const L10T3Progress({
    this.completed = false,
    this.introSeen = false,
    this.score = 0,
    this.attempts = 0,
    this.wrongClicks = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0),
       assert(wrongClicks >= 0);

  static const initial = L10T3Progress();

  @override
  final bool completed;
  final bool introSeen;
  @override
  final int score;
  @override
  final int attempts;
  @override
  final int wrongClicks;

  @override
  L10T3Progress copyWith({
    bool? completed,
    bool? introSeen,
    int? score,
    int? attempts,
    int? wrongClicks,
  }) => L10T3Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
    wrongClicks: wrongClicks ?? this.wrongClicks,
  );
}
