import 'package:codenect_project/data/l1_t1_dialogue.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/ui/mia_dialogue_screen.dart';
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Mia dialogue can be cancelled with Escape', (tester) async {
    var cancelled = false;
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MiaDialogueScreen(
          lines: l1T1IntroDialogue,
          onFinished: () async {
            finished = true;
          },
          onCancel: () => cancelled = true,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(cancelled, isTrue);
    expect(finished, isFalse);
  });

  testWidgets('Mia dialogue pauses with Escape when gameplay is active', (
    tester,
  ) async {
    var paused = false;
    var cancelled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MiaDialogueScreen(
          lines: l1T1IntroDialogue,
          onFinished: () async {},
          onCancel: () => cancelled = true,
          onPause: () => paused = true,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(paused, isTrue);
    expect(cancelled, isFalse);
  });

  testWidgets('unfinished puzzle can be closed with Escape', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: L1T1Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () => closed = true,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(closed, isTrue);
  });

  testWidgets('puzzle pauses with Escape when gameplay is active', (
    tester,
  ) async {
    var paused = false;
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: L1T1Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () => closed = true,
          onPause: () => paused = true,
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(paused, isTrue);
    expect(closed, isFalse);
  });

  testWidgets('empty submission asks the player to finish without an attempt', (
    tester,
  ) async {
    var progress = L1T1Progress.initial;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(find.text('FINISH THE TASK'), findsOneWidget);
    expect(progress.attempts, 0);
    expect(progress.score, 0);
  });

  testWidgets(
    'wrong answers apply the penalty and retry clears the wrong chips',
    (tester) async {
      var progress = L1T1Progress.initial;
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: PuzzleScreen(
            data: l1T1Puzzle,
            progress: progress,
            onProgressChanged: (next) async {
              progress = next;
            },
            onDone: () {},
          ),
        ),
      );
      await tester.tap(find.text('#include'));
      await tester.tap(find.text('viewTask'));
      await tester.tap(find.text('int'));
      await tester.tap(find.text('Submit answer'));
      await tester.pumpAndSettle();

      expect(find.text('WRONG ANSWER'), findsOneWidget);
      expect(progress.score, 0);
      expect(progress.attempts, 1);
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      expect(find.text('__________'), findsNWidgets(3));
    },
  );

  testWidgets('dropping a pool chip on a filled blank replaces its answer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: L1T1Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      ),
    );
    await tester.tap(find.text('#define'));

    final source = find.text('#include').first;
    final destination = find.text('#define').first;
    final destinationY = tester.getCenter(destination).dy;
    expect(
      find.ancestor(of: source, matching: find.byType(Draggable<String>)),
      findsOneWidget,
    );
    final delta = tester.getCenter(destination) - tester.getCenter(source);
    await tester.dragFrom(tester.getCenter(source), delta);
    await tester.pumpAndSettle();

    expect(tester.getCenter(find.text('#include').first).dy, destinationY);
  });

  testWidgets('correct answer records completion and shows explanations', (
    tester,
  ) async {
    var progress = L1T1Progress.initial;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen(
          data: l1T1Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );
    await tester.tap(find.text('#define'));
    await tester.tap(find.text('viewTasks'));
    await tester.tap(find.text('void'));
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l1T1Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(find.textContaining('#define MAX_TASKS 100'), findsOneWidget);
  });

  testWidgets('L1-T2 puzzle builds addTask and records completion', (
    tester,
  ) async {
    var progress = L1T2Progress.initial;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T2Progress>(
          data: l1T2Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );
    for (final answer in l1T2Puzzle.answers) {
      await tester.tap(find.text(answer));
    }
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l1T2Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.textContaining('TASK 2 COMPLETE'), findsOneWidget);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });
}
