import 'package:codenect_project/ui/level_eight_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hotel test prevents duplicate booking and checks out room 101', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(926, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LevelEightFinalTestScreen(
          onExit: () {},
          onComplete: () => completed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hotel-final-test-run')));
    await tester.pumpAndSettle();

    Future<void> enter(String value) async {
      await tester.enterText(
        find.byKey(const ValueKey('hotel-final-test-input')),
        value,
      );
      await tester.tap(find.byKey(const ValueKey('hotel-final-test-enter')));
      await tester.pumpAndSettle();
    }

    await enter('1');
    await enter('2');
    await enter('101');
    await enter('3');
    await enter('2');
    await enter('101');
    expect(find.text('Room is occupied.'), findsOneWidget);
    await enter('3');
    await enter('101');
    expect(find.text('Total bill: 3000.00'), findsOneWidget);
    await enter('1');
    expect(find.text('Room 101 (1000/night): Available'), findsOneWidget);
    await enter('4');

    expect(
      find.text(
        'Test result: View Rooms, Reserve Room and Check Out all work. '
        'The second booking of room 101 is refused, the bill is 3 × 1000 = '
        '3000.00, and the room is free again after check-out.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('hotel-final-test-continue')));
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
