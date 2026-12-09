import 'package:codenect_project/ui/level_seven_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'inventory test adds and views items, rejects overselling and alerts low stock',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelSevenFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('inventory-final-test-input')),
          value,
        );
        await tester.tap(
          find.byKey(const ValueKey('inventory-final-test-enter')),
        );
        await tester.pumpAndSettle();
      }

      Future<void> addItem(String name, String quantity, String price) async {
        await enter('1');
        await enter(name);
        await enter(quantity);
        await enter(price);
      }

      await addItem('Soap', '12', '5.00');
      await addItem('Sugar', '8', '2.50');
      await enter('2');
      await enter('3');
      await enter('2');
      await enter('-5');
      await enter('3');
      await enter('2');
      await enter('-9');
      expect(find.text('Not enough stock.'), findsOneWidget);
      await enter('4');
      expect(find.text('LOW: Sugar (3 left)'), findsOneWidget);
      await enter('5');

      expect(
        find.text(
          'Test result: Add Item, View Items, Update Stock and Low-Stock Alert '
          'all work. The sale of 9 is refused, and Sugar shows up in the '
          'low-stock alert.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('inventory-final-test-continue')),
      );
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
