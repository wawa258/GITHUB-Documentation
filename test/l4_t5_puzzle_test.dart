import 'package:codenect_project/data/l4_t5_puzzle_data.dart';
import 'package:codenect_project/models/l4_t5_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L4-T5 draggable answers assemble the grading menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L4T5Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L4T5Progress>(
          data: l4T5Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('main.c'), findsOneWidget);
    for (final (index, chip) in [
      (0, 'Class Summary'),
      (1, 'viewGrades'),
      (2, 'showSummary'),
      (3, '!='),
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
      expect(
        find.descendant(of: target, matching: find.text(chip)),
        findsOneWidget,
      );
    }

    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l4T5Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(find.textContaining(r'3. Class Summary\n4. Exit'), findsOneWidget);
    expect(find.textContaining('case 2: viewGrades(); break;'), findsOneWidget);
    expect(
      find.textContaining('case 3: showSummary(); break;'),
      findsOneWidget,
    );
    expect(find.textContaining('} while (choice != 4);'), findsOneWidget);
  });
}
