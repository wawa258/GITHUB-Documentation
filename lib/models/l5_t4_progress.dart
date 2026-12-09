import 'puzzle_progress.dart';

class L5T4Progress implements PuzzleProgress<L5T4Progress> {
  const L5T4Progress({
    this.completed = false,
    this.introSeen = false,
    this.score = 0,
    this.attempts = 0,
    this.wrongClicks = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0),
       assert(wrongClicks >= 0);

  static const initial = L5T4Progress();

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
  L5T4Progress copyWith({
    bool? completed,
    bool? introSeen,
    int? score,
    int? attempts,
    int? wrongClicks,
  }) => L5T4Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
    wrongClicks: wrongClicks ?? this.wrongClicks,
  );
}
