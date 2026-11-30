import 'package:codenect_project/data/tutorial_data.dart';
import 'package:codenect_project/ui/lesson_screen.dart';
import 'package:codenect_project/ui/test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
