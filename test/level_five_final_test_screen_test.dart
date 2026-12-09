import 'package:codenect_project/ui/level_five_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'library program completes the add, borrow, duplicate-borrow, return and exit cycle',
    (tester) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var completed = false;
      await tester.pumpWidget(
        MaterialApp(
          home: LevelFiveFinalTestScreen(
            onExit: () {},
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('library-final-test-run')));
      await tester.pumpAndSettle();

      Future<void> enter(String value) async {
        await tester.enterText(
          find.byKey(const ValueKey('library-final-test-input')),
          value,
        );
        await tester.tap(
          find.byKey(const ValueKey('library-final-test-enter')),
        );
        await tester.pumpAndSettle();
      }

      await enter('1');
      await enter('C Basics');
      await enter('Mrs. Garcia');
      await enter('2');
      await enter('3');
      await enter('1');
      await enter('3');
      await enter('1');
      expect(find.text('Book is not available'), findsOneWidget);
      await enter('2');
      expect(find.text('1. C Basics - Borrowed'), findsOneWidget);
      await enter('4');
      await enter('1');
      await enter('2');
      expect(find.text('1. C Basics - Available'), findsOneWidget);
      await enter('5');

      expect(
        find.text(
          'Test result: Add Book, View Books, Borrow and Return all work. '
          'The second student is told the book is not available, and after '
          'the return the book is back on the shelf.',
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey('library-final-test-continue')),
      );
      expect(completed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
