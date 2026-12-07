import 'package:codenect_project/data/l4_t4_puzzle_data.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/models/l4_t4_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L4-T4 identifies line 7 as the highest-grade comparison bug', () {
    expect(l4T4Puzzle.mode, PuzzleMode.findBug);
    expect(l4T4Puzzle.bugLine, 7);
    expect(l4T4Puzzle.correctChoice, 'A');
    expect(l4T4Puzzle.choices.map((choice) => choice.output), [
      'if (students[i].average > highest)',
      'if (students[i].average == highest)',
      'if (students[i].average <= lowest)',
    ]);
    expect(l4T4Puzzle.explanations.single.number, 7);
    expect(
      l4T4Puzzle.explanations.single.code,
      'if (students[i].average > highest)',
    );
  });

  testWidgets('L4-T4 requires finding line 7 before selecting the fix', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L4T4Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L4T4Progress>(
          data: l4T4Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('grade_functions.c'), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-line-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-fix-A')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('bug-line-7')));
    await tester.pumpAndSettle();
    expect(find.text('if (students[i].average > highest)'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bug-fix-A')));
    await tester.tap(find.text('Submit fix'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l4T4Puzzle.reward);
    expect(progress.attempts, 1);
    expect(progress.wrongClicks, 0);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
