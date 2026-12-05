import 'package:codenect_project/data/l2_t3_puzzle_data.dart';
import 'package:codenect_project/models/l2_t3_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L2-T3 shows the report code and predicts two present', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L2T3Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L2T3Progress>(
          data: l2T3Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('attendance_functions.c'), findsOneWidget);
    expect(find.text('Predict the Output'), findsOneWidget);
    expect(
      find.text('Maria - P, Juan - A, Ana - P, Present: 2'),
      findsOneWidget,
    );
    expect(find.textContaining('void viewReport() {'), findsOneWidget);
    expect(l2T3Puzzle.correctChoice, 'A');

    await tester.tap(find.text('A'));
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l2T3Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
