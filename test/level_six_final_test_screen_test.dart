import 'package:codenect_project/ui/level_six_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('water billing test computes low, medium and high tiers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(926, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: LevelSixFinalTestScreen(
          onExit: () {},
          onComplete: () => completed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('water-final-test-run')));
    await tester.pumpAndSettle();

    Future<void> enter(String value) async {
      await tester.enterText(
        find.byKey(const ValueKey('water-final-test-input')),
        value,
      );
      await tester.tap(find.byKey(const ValueKey('water-final-test-enter')));
      await tester.pumpAndSettle();
    }

    Future<void> addCustomer(
      String name,
      String previous,
      String current,
    ) async {
      await enter('1');
      await enter(name);
      await enter(previous);
      await enter(current);
    }

    await addCustomer('Rosa', '0', '8');
    await addCustomer('Pedro', '0', '18');
    await addCustomer('Lito', '0', '25');
    await enter('2');
    await enter('3');

    expect(find.text('Rosa: 120.00'), findsOneWidget);
    expect(find.text('Pedro: 360.00'), findsOneWidget);
    expect(find.text('Lito: 750.00'), findsOneWidget);

    await enter('4');
    expect(
      find.text(
        'Test result: Add Customer, Compute Bill and View Bills all work. '
        'Rosa pays the low rate, Pedro the medium rate, and Lito’s 25 units '
        'now get the highest rate.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('water-final-test-continue')));
    expect(completed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
