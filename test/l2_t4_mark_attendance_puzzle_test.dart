import 'package:codenect_project/data/l2_t4_puzzle_data.dart';
import 'package:codenect_project/models/l2_t4_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L2-T4 finds the invalid mark check and applies the while fix', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L2T4Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L2T4Progress>(
          data: l2T4Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('attendance_functions.c'), findsOneWidget);
    expect(find.text('Find the bug'), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-line-6')), findsOneWidget);
    expect(find.byKey(const ValueKey('bug-fix-A')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('bug-line-6')));
    await tester.pumpAndSettle();
    expect(find.text("while (mark != 'P' && mark != 'A') {"), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bug-fix-A')));
    await tester.tap(find.text('Submit fix'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l2T4Puzzle.reward);
    expect(progress.attempts, 1);
    expect(progress.wrongClicks, 0);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
