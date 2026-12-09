import 'package:codenect_project/data/helper_bot_data.dart';
import 'package:codenect_project/data/l10_t2_puzzle_data.dart';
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
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('drag tasks explain each option, skipping easy ones', () {
    final sections = helperSectionsFor(l1T1Puzzle);
    expect(sections.single.heading, 'ANSWER OPTIONS');
    final labels = sections.single.topics.map((t) => t.label).toList();
    expect(labels, containsAll(['#define', '#include', 'viewTasks', 'void']));
    expect(labels, isNot(contains('100')), reason: 'numbers are easy');

    final define = sections.single.topics.firstWhere(
      (t) => t.label == '#define',
    );
    expect(define.what, contains('constant'));
    expect(define.when, isNotNull);
    expect(define.example, '#define MAX_TASKS 100');

    final viewTask = sections.single.topics.firstWhere(
      (t) => t.label == 'viewTask',
    );
    expect(viewTask.warning, contains('"viewTasks" is also an option'));

    // Single letters and numbers like 'E', '1', '0' are left out.
    final l10t2 = helperSectionsFor(l10T2Puzzle).single.topics;
    for (final easy in ['E', 'B', '1', '0']) {
      expect(l10t2.map((t) => t.label), isNot(contains(easy)));
    }
  });

  test('every option of every choice task has a Helper Bot note', () {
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
      for (final choice in puzzle.choices) {
        expect(
          helperChoiceNotes[puzzle.id]?[choice.label],
          isNotNull,
          reason: '${puzzle.id} option ${choice.label}',
        );
      }
    }
  });

  test('predict and find-the-bug tasks explain options and code', () {
    final predict = helperSectionsFor(l10T3Puzzle);
    expect(predict.map((s) => s.heading), [
      'ANSWER OPTIONS',
      'CODE IN THIS TASK',
    ]);
    expect(predict.first.topics.map((t) => t.label), ['A', 'B', 'C', 'D']);

    // Before the bug is found: the code. After: the fixes too.
    final hunting = helperSectionsFor(l10T5Puzzle);
    expect(hunting.single.heading, 'CODE IN THIS TASK');
    expect(hunting.single.topics.map((t) => t.label), contains('fopen'));
    final fixing = helperSectionsFor(l10T5Puzzle, bugFound: true);
    expect(fixing.first.heading, 'FIX OPTIONS');
    expect(fixing.first.topics.map((t) => t.label), ['A', 'B', 'C']);
  });

  testWidgets('the HELPER button in a task explains a tapped option', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: L1T1Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('puzzle-helper-bot')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('helper-bot-panel')), findsOneWidget);
    expect(find.text('ANSWER OPTIONS'), findsOneWidget);
    expect(find.byKey(const ValueKey('helper-option-100')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('helper-option-#define')));
    await tester.pumpAndSettle();
    expect(find.text('#define (a compiler command)'), findsOneWidget);
    expect(find.text('WHAT IT IS'), findsOneWidget);
    expect(find.text('WHEN TO USE'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('helper-bot-back')));
    await tester.pumpAndSettle();
    expect(find.text('ANSWER OPTIONS'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('helper-bot-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('helper-bot-panel')), findsNothing);
  });
}
