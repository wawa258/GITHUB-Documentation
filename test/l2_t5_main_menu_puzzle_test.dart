import 'package:codenect_project/data/l2_t5_puzzle_data.dart';
import 'package:codenect_project/models/l2_t5_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L2-T5 draggable answers build the attendance menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L2T5Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L2T5Progress>(
          data: l2T5Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('main.c'), findsOneWidget);
    expect(
      find.byType(Draggable<String>),
      findsNWidgets(l2T5Puzzle.chips.length),
    );

    for (final (index, chip, poolKey) in [
      (0, 'Mark Attendance', 'answer-chip-Mark Attendance'),
      (1, 'addStudent', 'answer-chip-addStudent-1'),
      (2, 'viewReport', 'answer-chip-viewReport'),
      (3, '4', 'answer-chip-4'),
    ]) {
      final source = find.byKey(ValueKey(poolKey));
      final target = find.byKey(ValueKey('answer-blank-$index'));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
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
    expect(progress.score, l2T5Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(find.textContaining('case 1: addStudent(); break;'), findsOneWidget);
  });
}
