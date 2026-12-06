import 'package:codenect_project/data/l3_t3_puzzle_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L3-T3 predicts only the active appointments', () {
    expect(l3T3Puzzle.choices.map((choice) => choice.label), [
      'A',
      'B',
      'C',
      'D',
    ]);
    expect(l3T3Puzzle.correctChoice, 'B');
    expect(l3T3Puzzle.isCorrectChoice('B'), isTrue);
    expect(l3T3Puzzle.isCorrectChoice('A'), isFalse);
    expect(l3T3Puzzle.choices[1].output, 'ID 1: Ana\nID 3: Carla');
    expect(
      l3T3Puzzle.fixedLines[9],
      '        if (appointments[i].active == 1) {',
    );
    expect(
      l3T3Puzzle.explanations.single.description,
      contains('Ben has active = 0 and is skipped.'),
    );
  });
}
