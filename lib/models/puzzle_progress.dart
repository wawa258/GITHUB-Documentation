abstract interface class PuzzleProgress<P extends PuzzleProgress<P>> {
  bool get completed;
  int get score;
  int get attempts;

  P copyWith({bool? completed, int? score, int? attempts});
}
