import 'package:codenect_project/data/tutorial_data.dart';
import 'package:codenect_project/ui/computer_screen.dart';
import 'package:codenect_project/ui/lesson_screen.dart';
import 'package:codenect_project/ui/test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('computer overlay fits landscape phone sizes without overlap', (
    tester,
  ) async {
    for (final size in [
      const Size(640, 360),
      const Size(844, 390),
      const Size(915, 412),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: ComputerScreen(onStart: () {}, onLeave: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('START TUTORIAL'), findsOneWidget, reason: '$size');
      expect(find.text('Leave computer'), findsOneWidget, reason: '$size');
      expect(
        find.text('C BASICS · TUTORIAL · WILLOWMERE HAMLET'),
        findsOneWidget,
        reason: '$size',
      );
      expect(find.text('Welcome to the C Basics Tutorial'), findsOneWidget);
      expect(find.text('hello.c'), findsOneWidget, reason: '$size');
      expect(tester.takeException(), isNull, reason: '$size');
    }

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  });

  testWidgets('lesson code preview scrolls horizontally', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final horizontalScroll = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LessonScreen(
          lesson: allLessons.first,
          onBack: () {},
          onTakeTest: () {},
        ),
      ),
    );
    expect(horizontalScroll, findsOneWidget);
    await tester.drag(horizontalScroll, const Offset(-160, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('all lessons and two-question tests fit landscape screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final lesson in allLessons) {
      await tester.pumpWidget(
        MaterialApp(
          home: LessonScreen(lesson: lesson, onBack: () {}, onTakeTest: () {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(lesson.heading), findsOneWidget);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Lesson ${lesson.number} should fit in landscape.',
      );

      var passedScore = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: TestScreen(
            lesson: lesson,
            onPassed: (score) => passedScore = score,
            onExit: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('QUESTION 1 / ${lesson.questions.length}'),
        findsOneWidget,
      );

      for (var index = 0; index < lesson.questions.length; index++) {
        final question = lesson.questions[index];
        await tester.tap(find.text(question.options[question.correctIndex]));
        await tester.pump();
        await tester.tap(find.text('CHECK ANSWER'));
        await tester.pump();

        if (index < lesson.questions.length - 1) {
          await tester.tap(find.text('NEXT QUESTION'));
          await tester.pump();
          expect(
            find.text('QUESTION ${index + 2} / ${lesson.questions.length}'),
            findsOneWidget,
          );
        } else {
          expect(find.text(kAfterTestLabel), findsOneWidget);
          await tester.tap(find.text(kAfterTestLabel));
          expect(passedScore, lesson.questions.length);
        }

        expect(
          tester.takeException(),
          isNull,
          reason: 'Lesson ${lesson.number}, question ${index + 1} should fit.',
        );
      }
    }
  });
}
