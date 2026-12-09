import 'package:codenect_project/ui/level_nine_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'bus test reserves and cancels a seat and rejects an out-of-range row',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelNineFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bus-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('bus-final-test-input')),
          value,
        );
        await tester.tap(find.byKey(const ValueKey('bus-final-test-enter')));
        await tester.pumpAndSettle();
      }

      await enter('1');
      await enter('2');
      await enter('2');
      await enter('3');
      await enter('1');
      expect(find.text('0 0 X 0'), findsOneWidget);
      await enter('3');
      await enter('2');
      await enter('3');
      expect(find.text('Seat cancelled.'), findsOneWidget);
      await enter('1');
      await enter('3');
      await enter('15');
      await enter('1');
      expect(find.text('Invalid seat.'), findsOneWidget);
      await enter('4');

      expect(
        find.text(
          'Test result: Show Seats, Reserve Seat and Cancel Seat all work. '
          'Row 2, seat 3 shows as X, then opens again after the cancel, and '
          'row 15 is rejected as an invalid seat.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('bus-final-test-continue')));
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
