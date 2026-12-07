import 'package:codenect_project/data/l4_t1_puzzle_data.dart';
import 'package:codenect_project/models/l4_t1_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L4-T1 draggable answers complete the grade header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L4T1Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L4T1Progress>(
          data: l4T1Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('grade_functions.h'), findsOneWidget);
    for (final (index, chip) in [
      (0, 'grades'),
      (1, 'float'),
      (2, 'showSummary'),
    ]) {
      final source = find.byKey(ValueKey('answer-chip-$chip'));
      final target = find.byKey(ValueKey('answer-blank-$index'));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.dragFrom(
        tester.getCenter(source),
        tester.getCenter(target) - tester.getCenter(source),
      );
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l4T1Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(find.textContaining('float grades[3];'), findsOneWidget);
    expect(
      find.textContaining('float computeAverage(float a, float b, float c);'),
      findsOneWidget,
    );
    expect(find.textContaining('void showSummary();'), findsOneWidget);
  });
}
