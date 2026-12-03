import 'puzzle_progress.dart';

class L1T2Progress implements PuzzleProgress<L1T2Progress> {
  const L1T2Progress({
    this.completed = false,
    this.introSeen = false,
    this.score = 0,
    this.attempts = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0);

  static const initial = L1T2Progress();

  @override
  final bool completed;
  final bool introSeen;
  @override
  final int score;
  @override
  final int attempts;

  @override
  L1T2Progress copyWith({
    bool? completed,
    bool? introSeen,
    int? score,
    int? attempts,
  }) => L1T2Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
  );
}
