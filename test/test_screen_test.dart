import 'package:codenect_project/data/tutorial_data.dart';
import 'package:codenect_project/ui/test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('answer feedback tracks first-try score and advances', (
    tester,
  ) async {
    var passedScore = -1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (score) => passedScore = score,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('NO ANSWER'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('start()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('WRONG ANSWER'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('NO ANSWER'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('main()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('QUESTION 1 / 2'), findsOneWidget);
    expect(find.text('CORRECT!'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text('HINT'), findsNothing);
    expect(find.text('NEXT QUESTION'), findsOneWidget);

    await tester.tap(find.text('NEXT QUESTION'));
    await tester.pump();
    expect(find.text('QUESTION 2 / 2'), findsOneWidget);
    expect(
      find.text(r'What does \n do inside a printf string?'),
      findsOneWidget,
    );
    expect(find.text('1. What does'), findsNothing);

    await tester.tap(find.text('Ends the program'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('WRONG ANSWER'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('NO ANSWER'), findsOneWidget);
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Starts a new line'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('CORRECT!'), findsOneWidget);
    expect(find.text('0 / 2'), findsOneWidget);
    expect(find.text(kAfterTestLabel), findsOneWidget);
    await tester.tap(find.text(kAfterTestLabel));
    expect(passedScore, 0);
  });

  testWidgets('first-try correct answers increase the score', (tester) async {
    var passedScore = -1;
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (score) => passedScore = score,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('main()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.text('NEXT QUESTION'));
    await tester.pump();
    await tester.tap(find.text('Starts a new line'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.text(kAfterTestLabel));
    expect(passedScore, 2);
  });

  testWidgets('a missed question does not prevent later first-try points', (
    tester,
  ) async {
    var passedScore = -1;
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (score) => passedScore = score,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('start()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('main()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('0 / 2'), findsOneWidget);

    await tester.tap(find.text('NEXT QUESTION'));
    await tester.pump();
    await tester.tap(find.text('Starts a new line'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.text(kAfterTestLabel));
    expect(passedScore, 1);
  });

  testWidgets('changing lessons resets the score and first-try state', (
    tester,
  ) async {
    var passedScore = -1;
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (_) {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('main()'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(2)!,
          onPassed: (score) => passedScore = score,
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('QUESTION 1 / 2'), findsOneWidget);
    expect(find.text('Which type stores a single character?'), findsOneWidget);

    await tester.tap(find.text('char'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.text('NEXT QUESTION'));
    await tester.pump();
    await tester.tap(find.text('int score = 10;'));
    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.text(kAfterTestLabel));
    expect(passedScore, 2);
  });

  testWidgets('Escape exits the test without passing', (tester) async {
    var exited = false;
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (_) {},
          onExit: () => exited = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final backButton = find.bySemanticsLabel('Back');
    expect(tester.getSize(backButton), const Size(44, 44));
    await tester.tap(backButton);
    expect(exited, isTrue);
    exited = false;
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(exited, isTrue);
    exited = false;
    await tester.binding.handlePopRoute();
    expect(exited, isTrue);
  });

  testWidgets('feedback popup fits a small phone viewport', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TestScreen(
          lesson: lessonByNumber(1)!,
          onPassed: (_) {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('CHECK ANSWER'));
    await tester.pumpAndSettle();
    expect(find.text('NO ANSWER'), findsOneWidget);
  });
}
