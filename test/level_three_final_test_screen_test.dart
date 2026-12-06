import 'package:codenect_project/ui/level_three_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'clinic program books, views, searches, cancels, and exits successfully',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelThreeFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('clinic-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('clinic-final-test-input')),
          value,
        );
        await tester.tap(find.byKey(const ValueKey('clinic-final-test-enter')));
        await tester.pumpAndSettle();
      }

      await enter('1');
      await enter('Ana Rivera');
      await enter('34');
      await enter('Dr. Reyes');
      await enter('2026-12-10');
      await enter('09:00 AM');
      await enter('Annual checkup');

      await enter('1');
      await enter('Ben Cruz');
      await enter('42');
      await enter('Dr. Reyes');
      await enter('2026-12-10');
      await enter('09:30 AM');
      await enter('Follow-up');
      expect(find.byIcon(Icons.check_circle), findsOneWidget);

      await enter('2');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      await enter('3');
      await enter('Ana');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
      await enter('4');
      await enter('2');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(4));
      await enter('2');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(5));
      await enter('5');
      expect(find.byIcon(Icons.check_circle), findsNWidgets(6));

      expect(
        find.text(
          'Test result: Book, View, Search and Cancel all work. Ben’s appointment is cancelled, so the list shows only Ana.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('clinic-final-test-continue')),
      );
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
