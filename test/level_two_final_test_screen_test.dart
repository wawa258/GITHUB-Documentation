import 'package:codenect_project/ui/level_two_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'attendance program rejects X, reports two present, and exits successfully',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelTwoFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('attendance-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('attendance-final-test-input')),
          value,
        );
        await tester.tap(
          find.byKey(const ValueKey('attendance-final-test-enter')),
        );
        await tester.pumpAndSettle();
      }

      await enter('1');
      await enter('Maria Santos');
      await enter('1');
      await enter('Juan Cruz');
      await enter('1');
      await enter('Ana Diaz');
      await enter('2');
      await enter('P');
      await enter('X');
      expect(find.text('Invalid letter. Please type P or A:'), findsOneWidget);
      await enter('P');
      await enter('A');
      await enter('3');
      expect(find.text('Present: 2'), findsOneWidget);
      await enter('4');

      expect(
        find.text('Test passed: three students, X rejected, Present: 2.'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('attendance-final-test-continue')),
      );
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
