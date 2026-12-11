import 'package:codenect_project/data/points_rules.dart';
import 'package:codenect_project/data/l1_t1_dialogue.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/data/wrong_answer_reasons.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/models/l1_t3_progress.dart';
import 'package:codenect_project/models/l1_t4_progress.dart';
import 'package:codenect_project/models/l1_t5_progress.dart';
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

  testWidgets('Mia dialogue fits a small landscape phone screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(568, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MiaDialogueScreen(
          lines: l1T1IntroDialogue,
          onFinished: () async {},
          onCancel: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('MIA'), findsOneWidget);
    expect(
      tester.getSize(find.text(l1T1IntroDialogue.first.text)).width,
      lessThan(520),
    );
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

    await tester.tap(find.text('Check answer'));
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
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();

      expect(find.text('WRONG ANSWER'), findsOneWidget);
      // Each wrong blank says why it is wrong.
      expect(find.textContaining('Blank 1: #include MAX_TASKS 100'), findsOne);
      expect(find.textContaining('brings another file'), findsOne);
      expect(find.textContaining('almost the right name'), findsOne);
      expect(find.textContaining('whole numbers'), findsOne);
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
    await tester.tap(find.text('Check answer'));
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
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l1T2Puzzle.reward);
    expect(progress.attempts, 1);
    expect(find.textContaining('TASK 2 COMPLETE'), findsOneWidget);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });

  test('L1-T2 focuses on four tokens without repeating Task 1 setup', () {
    expect(l1T2Puzzle.answers, ['>=', 'fgets', '0', '++']);
    expect(l1T2Puzzle.blanks, hasLength(4));
    expect(l1T2Puzzle.fixedLines[1], 'void addTask() {');
    expect(l1T2Puzzle.fixedLines.values, isNot(contains('int taskCount = 0;')));
  });

  testWidgets('completed L1-T2 fits a landscape phone without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T2Progress>(
          data: l1T2Puzzle,
          progress: const L1T2Progress(
            completed: true,
            introSeen: true,
            score: 1000,
            attempts: 1,
          ),
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('DONE'), findsOneWidget);
    expect(find.textContaining('OVERFLOWED'), findsNothing);
  });

  testWidgets('L1-T3 predicts output and records answer attempts', (
    tester,
  ) async {
    var progress = L1T3Progress.initial;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T3Progress>(
          data: l1T3Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(find.text('WRONG ANSWER'), findsOneWidget);
    expect(find.text(wrongChoiceReasons['L1-T3']!['B']!), findsOneWidget);
    expect(progress.completed, isFalse);
    expect(progress.score, 0);
    expect(progress.attempts, 1);
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A'));
    await tester.tap(find.text('Submit answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l1T3Puzzle.reward);
    expect(progress.attempts, 2);
    expect(find.textContaining('TASK 3 COMPLETE'), findsOneWidget);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
  });

  test('L1-T3 options show all three tasks and the correct done mark', () {
    expect(l1T3Puzzle.correctChoice, 'A');
    expect(l1T3Puzzle.choices.map((choice) => choice.label), [
      'A',
      'B',
      'C',
      'D',
    ]);
    expect(
      l1T3Puzzle.choices.first.output,
      '[ ] Buy notebook\n[x] Do laundry\n[ ] Study C',
    );
    expect(
      l1T3Puzzle.fixedLines[5],
      '    for (int i = 0; i < taskCount; i++) {',
    );
  });

  testWidgets('L1-T3 prediction choices fit a landscape phone', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T3Progress>(
          data: l1T3Puzzle,
          progress: L1T3Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Predict the Output'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(
      find.text('[ ] Buy notebook\n[x] Do laundry\n[ ] Study C'),
      findsOneWidget,
    );
  });

  testWidgets('long code lines can scroll horizontally and vertically', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T3Progress>(
          data: l1T3Puzzle,
          progress: L1T3Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      ),
    );

    final scrollViews = tester.widgetList<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(
      scrollViews.any(
        (scrollView) => scrollView.scrollDirection == Axis.horizontal,
      ),
      isTrue,
    );
    expect(
      scrollViews.any(
        (scrollView) => scrollView.scrollDirection == Axis.vertical,
      ),
      isTrue,
    );

    final horizontalScroll = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(horizontalScroll, const Offset(-240, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'L1-T4 reveals fixes after finding the bug and penalizes misses',
    (tester) async {
      var progress = L1T4Progress.initial;
      tester.view.physicalSize = const Size(640, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: PuzzleScreen<L1T4Progress>(
            data: l1T4Puzzle,
            progress: progress,
            onProgressChanged: (next) async {
              progress = next;
            },
            onDone: () {},
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Find the bug'), findsOneWidget);
      expect(find.text('done[n - 1] = 1;'), findsNothing);
      expect(find.text('Submit fix'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('bug-line-4')));
      await tester.pumpAndSettle();
      expect(progress.wrongClicks, 1);
      expect(find.textContaining('Wrong line. -10 points.'), findsOneWidget);
      expect(find.textContaining("Line 4 isn't the bug."), findsOneWidget);
      expect(find.text('WRONG LINE: -10 PTS'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bug-line-5')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('done[n - 1] = 1;'), findsOneWidget);

      final wrongFix = find.byKey(const ValueKey('bug-fix-B'));
      await tester.ensureVisible(wrongFix);
      await tester.tap(wrongFix);
      await tester.tap(find.text('Submit fix'));
      await tester.pumpAndSettle();
      expect(find.text('WRONG ANSWER'), findsOneWidget);
      expect(find.text(wrongChoiceReasons['L1-T4']!['B']!), findsOneWidget);
      // The wrong fix is one wrong answer (a try), not a second wrong click.
      expect(progress.wrongClicks, 1);
      expect(progress.attempts, 1);

      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();
      final correctFix = find.byKey(const ValueKey('bug-fix-A'));
      await tester.ensureVisible(correctFix);
      await tester.tap(correctFix);
      await tester.tap(find.text('Submit fix'));
      await tester.pumpAndSettle();

      expect(progress.completed, isTrue);
      expect(progress.score, 999);
      expect(progress.wrongClicks, 1);
      expect(progress.attempts, 2);
      // One wrong line + one wrong fix = 2 wrong answers = -20 points.
      expect(
        PointsRules.wrongAnswers(
          attempts: progress.attempts,
          completed: progress.completed,
          wrongClicks: progress.wrongClicks,
        ),
        2,
      );
      expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('L1-T5 builds main.c with the drag-answer menu pieces', (
    tester,
  ) async {
    var progress = L1T5Progress.initial;
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PuzzleScreen<L1T5Progress>(
          data: l1T5Puzzle,
          progress: progress,
          onProgressChanged: (next) async {
            progress = next;
          },
          onDone: () {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(l1T5Puzzle.mode, PuzzleMode.drag);
    expect(find.text('main.c'), findsOneWidget);
    expect(find.text('Drag the Answer'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('answer-chip-TO-DO LIST')),
        matching: find.byType(Draggable<String>),
      ),
      findsOneWidget,
    );
    for (final answer in l1T5Puzzle.answers) {
      await tester.tap(find.byKey(ValueKey('answer-chip-$answer')));
    }
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();

    expect(progress.completed, isTrue);
    expect(progress.score, l1T5Puzzle.reward);
    expect(find.text('CORRECT ANSWER · WHY IT WORKS'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
