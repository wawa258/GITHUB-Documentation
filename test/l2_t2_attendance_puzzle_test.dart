import 'package:codenect_project/data/l2_t2_puzzle_data.dart';
import 'package:codenect_project/models/l2_t2_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L2-T2 answers can be dragged to complete addStudent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L2T2Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L2T2Progress>(
          data: l2T2Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('attendance_functions.c'), findsOneWidget);
    expect(
      find.byType(Draggable<String>),
      findsNWidgets(l2T2Puzzle.chips.length),
    );

    for (final (index, chip) in [
      (0, 'stdin'),
      (1, 'strcspn'),
      (2, 'A'),
      (3, '++'),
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
    expect(progress.score, l2T2Puzzle.reward);
    expect(progress.attempts, 1);
    expect(
      find.textContaining('fgets(students[studentCount], 50, stdin)'),
      findsOneWidget,
    );
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
