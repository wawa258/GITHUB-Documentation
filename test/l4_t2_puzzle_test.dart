import 'package:codenect_project/data/l4_t2_puzzle_data.dart';
import 'package:codenect_project/models/l4_t2_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L4-T2 draggable answers complete grade entry and averaging', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L4T2Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L4T2Progress>(
          data: l4T2Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('grade_functions.c'), findsOneWidget);
    for (final (index, chip) in [(0, '%f'), (1, '++'), (2, '/')]) {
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
    expect(progress.score, l4T2Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(find.textContaining('scanf("%f", &s.grades[i]);'), findsOneWidget);
    expect(find.textContaining('studentCount++;'), findsOneWidget);
    expect(find.textContaining('return (a + b + c) / 3;'), findsOneWidget);
  });
}
