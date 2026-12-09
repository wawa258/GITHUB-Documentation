import 'package:codenect_project/ui/level_ten_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'airplane test books both classes, cancels a seat, views the map and saves',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelTenFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('airplane-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('airplane-final-test-input')),
          value,
        );
        await tester.tap(
          find.byKey(const ValueKey('airplane-final-test-enter')),
        );
        await tester.pumpAndSettle();
      }

      Future<void> bookTicket(
        String passenger,
        String seat,
        String seatClass,
      ) async {
        await enter('2');
        await enter(passenger);
        await enter(seat);
        await enter(seatClass);
      }

      await bookTicket('Ada', '1 1', 'B');
      await bookTicket('Ben', '1 2', 'E');
      await enter('1');
      expect(find.text('Row 1: X X . .'), findsOneWidget);
      await enter('3');
      await enter('1 1');
      await enter('1');
      expect(find.text('Row 1: . X . .'), findsOneWidget);
      await enter('4');
      await enter('5');

      expect(
        find.text(
          'Test result: Show Seat Map, Book Ticket, Cancel Ticket and Save '
          'Flight all work. The map shows the booked seats, the cancelled '
          'seat is freed, and the flight is saved. The whole airport system passes.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('airplane-final-test-continue')),
      );
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
