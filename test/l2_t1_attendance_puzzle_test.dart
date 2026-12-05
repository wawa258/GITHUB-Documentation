import 'package:codenect_project/data/l2_t1_puzzle_data.dart';
import 'package:codenect_project/models/l2_t1_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L2-T1 uses draggable chips to complete the attendance header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L2T1Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L2T1Progress>(
          data: l2T1Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('attendance_functions.h'), findsOneWidget);
    expect(
      find.byType(Draggable<String>),
      findsNWidgets(l2T1Puzzle.chips.length),
    );

    for (final (index, chip) in [
      (0, 'MAX_STUDENTS'),
      (1, 'addStudent'),
      (2, 'void'),
    ]) {
      final source = find.byKey(ValueKey('answer-chip-$chip'));
      final target = find.byKey(ValueKey('answer-blank-$index'));
      await tester.dragFrom(
        tester.getCenter(source),
        tester.getCenter(target) - tester.getCenter(source),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: target, matching: find.text(chip)),
        findsOneWidget,
      );
    }

    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l2T1Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.textContaining('#define MAX_STUDENTS 40'), findsOneWidget);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
