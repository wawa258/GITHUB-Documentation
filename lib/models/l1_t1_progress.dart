class L1T1Progress {
  const L1T1Progress({
    this.completed = false,
    this.introSeen = false,
    this.score = 0,
    this.attempts = 0,
  }) : assert(score >= 0),
       assert(attempts >= 0);

  static const initial = L1T1Progress();

  final bool completed;
  final bool introSeen;
  final int score;
  final int attempts;

  L1T1Progress copyWith({
    bool? completed,
    bool? introSeen,
    int? score,
    int? attempts,
  }) => L1T1Progress(
    completed: completed ?? this.completed,
    introSeen: introSeen ?? this.introSeen,
    score: score ?? this.score,
    attempts: attempts ?? this.attempts,
  );
}
