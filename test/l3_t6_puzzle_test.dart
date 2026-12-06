import 'package:codenect_project/data/l3_t6_puzzle_data.dart';
import 'package:codenect_project/models/l3_t6_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L3-T6 draggable answers assemble the main menu', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L3T6Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L3T6Progress>(
          data: l3T6Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('main.c'), findsOneWidget);
    for (final (index, chip, poolKey) in [
      (0, 'break;', 'answer-chip-break;'),
      (1, 'viewAppointments', 'answer-chip-viewAppointments'),
      (2, '5', 'answer-chip-5'),
      (3, '!=', 'answer-chip-!='),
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
    expect(progress.score, l3T6Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(
      find.textContaining('case 1: bookAppointment(); break;'),
      findsOneWidget,
    );
    expect(
      find.textContaining('case 2: viewAppointments(); break;'),
      findsOneWidget,
    );
    expect(find.textContaining('} while (choice != 5);'), findsOneWidget);
  });
}
