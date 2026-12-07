import 'package:codenect_project/data/l4_t3_puzzle_data.dart';
import 'package:codenect_project/models/l4_t3_progress.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('L4-T3 predicts two averages formatted to two decimals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var progress = L4T3Progress.initial;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L4T3Progress>(
          data: l4T3Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(find.text('grade_functions.c'), findsOneWidget);
    expect(find.text('Predict the Output'), findsOneWidget);
    expect(find.text('Ana: 85.00\nBen: 75.00'), findsOneWidget);
    expect(find.text('Ana: 85\nBen: 75'), findsOneWidget);
    expect(find.text('Ana: 85.0\nBen: 75.0'), findsOneWidget);
    expect(find.text('Ana: 85.000000\nBen: 75.000000'), findsOneWidget);
    expect(l4T3Puzzle.correctChoice, 'A');

    await tester.tap(find.text('A'));
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l4T3Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
