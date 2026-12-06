import 'package:codenect_project/data/l3_t5_puzzle_data.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/models/l3_t5_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('L3-T5 identifies the active flag assignment as the bug', () {
    expect(l3T5Puzzle.mode, PuzzleMode.findBug);
    expect(l3T5Puzzle.bugLine, 7);
    expect(l3T5Puzzle.correctChoice, 'A');
    expect(l3T5Puzzle.choices.map((choice) => choice.label), ['A', 'B', 'C']);
    expect(l3T5Puzzle.choices.map((choice) => choice.output), [
      'appointments[i].active = 0;',
      'appointments[i].id = 0;',
      'appointmentCount--;',
    ]);
    expect(l3T5Puzzle.fixedLines[7], '            appointments[i].active = 1;');
    expect(l3T5Puzzle.explanations.single.number, 7);
    expect(l3T5Puzzle.explanations.single.code, 'appointments[i].active = 0;');
  });

  testWidgets('L3-T5 requires finding line 7 before selecting the fix', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L3T5Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L3T5Progress>(
          data: l3T5Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('appointment_functions.c'), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-line-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-fix-A')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('bug-line-7')));
    await tester.pumpAndSettle();
    expect(find.text('appointments[i].active = 0;'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bug-fix-A')));
    await tester.tap(find.text('Submit fix'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l3T5Puzzle.reward);
    expect(progress.attempts, 1);
    expect(progress.wrongClicks, 0);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
