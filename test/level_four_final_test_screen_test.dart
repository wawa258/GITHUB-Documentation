import 'package:codenect_project/ui/level_four_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'grading program adds students, views averages, summarizes, and exits',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelFourFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('grade-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('grade-final-test-input')),
          value,
        );
        await tester.tap(find.byKey(const ValueKey('grade-final-test-enter')));
        await tester.pumpAndSettle();
      }

      await enter('1');
      await enter('Ana');
      await enter('80');
      await enter('85');
      await enter('90');
      await enter('1');
      await enter('Ben');
      await enter('70');
      await enter('75');
      await enter('80');
      await enter('2');
      expect(find.text('Ana: 85.00'), findsOneWidget);
      expect(find.text('Ben: 75.00'), findsOneWidget);
      await enter('3');
      expect(find.text('Class average: 80.00'), findsOneWidget);
      expect(find.text('Highest: 85.00'), findsOneWidget);
      expect(find.text('Lowest: 75.00'), findsOneWidget);
      await enter('4');

      expect(
        find.text(
          'Test result: Add Grades, View Grades and Class Summary all work. The averages match the hand calculation, and the highest grade is now correct.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('grade-final-test-continue')));
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('exiting without testing the grade functions cannot continue', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(926, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: LevelFourFinalTestScreen(onExit: () {}, onComplete: () {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('grade-final-test-run')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('grade-final-test-input')),
      '4',
    );
    await tester.tap(find.byKey(const ValueKey('grade-final-test-enter')));
    await tester.pumpAndSettle();

    expect(
      find.text('Test incomplete. Run the program and try again.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('grade-final-test-continue')),
      findsNothing,
    );
  });
}
