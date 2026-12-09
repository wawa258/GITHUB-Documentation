import 'package:codenect_project/data/l10_t3_puzzle_data.dart';
import 'package:codenect_project/data/l10_t5_puzzle_data.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/data/l2_t3_puzzle_data.dart';
import 'package:codenect_project/data/l2_t4_puzzle_data.dart';
import 'package:codenect_project/data/l3_t3_puzzle_data.dart';
import 'package:codenect_project/data/l3_t5_puzzle_data.dart';
import 'package:codenect_project/data/l4_t3_puzzle_data.dart';
import 'package:codenect_project/data/l4_t4_puzzle_data.dart';
import 'package:codenect_project/data/l5_t3_puzzle_data.dart';
import 'package:codenect_project/data/l5_t5_puzzle_data.dart';
import 'package:codenect_project/data/l6_t3_puzzle_data.dart';
import 'package:codenect_project/data/l6_t4_puzzle_data.dart';
import 'package:codenect_project/data/l7_t3_puzzle_data.dart';
import 'package:codenect_project/data/l7_t5_puzzle_data.dart';
import 'package:codenect_project/data/l8_t3_puzzle_data.dart';
import 'package:codenect_project/data/l8_t4_puzzle_data.dart';
import 'package:codenect_project/data/l9_t3_puzzle_data.dart';
import 'package:codenect_project/data/l9_t4_puzzle_data.dart';
import 'package:codenect_project/data/wrong_answer_reasons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every wrong choice in every choice task has a written reason', () {
    const puzzles = [
      l1T3Puzzle,
      l1T4Puzzle,
      l2T3Puzzle,
      l2T4Puzzle,
      l3T3Puzzle,
      l3T5Puzzle,
      l4T3Puzzle,
      l4T4Puzzle,
      l5T3Puzzle,
      l5T5Puzzle,
      l6T3Puzzle,
      l6T4Puzzle,
      l7T3Puzzle,
      l7T5Puzzle,
      l8T3Puzzle,
      l8T4Puzzle,
      l9T3Puzzle,
      l9T4Puzzle,
      l10T3Puzzle,
      l10T5Puzzle,
    ];
    for (final puzzle in puzzles) {
      final written = wrongChoiceReasons[puzzle.id] ?? const {};
      for (final choice in puzzle.choices) {
        if (choice.label == puzzle.correctChoice) {
          expect(
            written.containsKey(choice.label),
            isFalse,
            reason: '${puzzle.id} ${choice.label} is the right answer',
          );
          continue;
        }
        expect(
          written[choice.label],
          isNotNull,
          reason: '${puzzle.id} choice ${choice.label} needs a reason',
        );
      }
    }
  });

  test('fill-in-the-blank reasons explain the mistake', () {
    // Blank 2 needs viewTasks; blank 3 needs void.
    expect(
      wrongBlankReason(l1T1Puzzle, 1, 'viewTask'),
      allOf(
        startsWith('Blank 2: void viewTask();'),
        contains('almost the right name'),
      ),
    );
    expect(
      wrongBlankReason(l1T1Puzzle, 0, '#include'),
      contains('brings another file into the program'),
    );
    expect(
      wrongBlankReason(l1T1Puzzle, 2, 'int'),
      contains('the type for whole numbers'),
    );
    // The right piece in the wrong place.
    expect(
      wrongBlankReason(l1T1Puzzle, 2, 'viewTasks'),
      contains('belongs in blank 2'),
    );
    expect(wrongBlankReason(l1T1Puzzle, 0, null), 'Blank 1 is still empty.');
    // The reason never gives the answer away.
    expect(
      wrongBlankReason(l1T1Puzzle, 0, '#include'),
      isNot(contains('#define')),
    );
  });

  test('lines that are not the bug say so', () {
    expect(wrongLineReason(l1T4Puzzle, 4), startsWith("Line 4 isn't the bug."));
    expect(wrongLineReason(l1T4Puzzle, 7), contains('closes a block'));
  });
}
