abstract interface class PuzzleProgress<P extends PuzzleProgress<P>> {
  bool get completed;
  int get score;
  int get attempts;
  int get wrongClicks;

  P copyWith({bool? completed, int? score, int? attempts, int? wrongClicks});
}
