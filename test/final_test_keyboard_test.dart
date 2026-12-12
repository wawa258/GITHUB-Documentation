import 'package:codenect_project/ui/final_test_frame.dart';
import 'package:codenect_project/ui/level_eight_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prompts that want a number open the number pad', () {
    const number = TextInputType.numberWithOptions(signed: true, decimal: true);
    const numeric = [
      'Type a menu choice (1-4)',
      'Enter 1-5',
      'Enter a task number',
      'Type a room number',
      'Type the number of nights',
      'Type a row number',
      'Type a seat number',
      'Type an item number',
      'Type a quantity',
      'Type an item price',
      'Type patient age',
      'Type the current reading',
      'Type the previous reading',
      'Type a grade',
      'Type a positive or negative change',
      'Enter the book ID',
      'Type appointment ID',
    ];
    for (final hint in numeric) {
      expect(finalTestKeyboardFor(hint), number, reason: hint);
    }
    const text = [
      'Type a passenger name',
      'Type a student name',
      'Type a patient name',
      'Type an item name',
      'Type a customer name',
      'Enter a title',
      'Enter an author',
      'Type B or E',
      'Type P or A (try X once)',
      'Type a task, then press Enter',
      'Type appointment date',
      'Type appointment time',
      'Type appointment reason',
      'Type doctor name',
      'Type row and seat (e.g. 1 1)',
      'Run the program to begin',
    ];
    for (final hint in text) {
      expect(finalTestKeyboardFor(hint), TextInputType.text, reason: hint);
    }
  });

  testWidgets('the answer box and newest output stay above the keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: LevelEightFinalTestScreen(onExit: () {}, onComplete: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('hotel-final-test-run')));
    await tester.pumpAndSettle();
    final input = find.byKey(const ValueKey('hotel-final-test-input'));
    final field = tester.widget<TextField>(input);
    expect(field.keyboardType, isNot(TextInputType.text));
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);

    // The phone keyboard covers the bottom 200 px of the 360 px screen.
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('final-test-typing-view')), findsOne);
    expect(tester.getRect(input).bottom, lessThanOrEqualTo(160));
    expect(tester.getRect(input).top, greaterThan(0));
    expect(
      tester
          .getRect(find.byKey(const ValueKey('hotel-final-test-enter')))
          .bottom,
      lessThanOrEqualTo(160),
    );
    // The menu the program just printed is visible right above the box.
    final prompt = find.textContaining('Enter choice', findRichText: true);
    if (prompt.evaluate().isNotEmpty) {
      final rect = tester.getRect(prompt.last);
      expect(rect.bottom, lessThanOrEqualTo(160));
      expect(rect.top, greaterThanOrEqualTo(0));
    }
    expect(find.text('TEST CHECKLIST'), findsOne);

    // Typing and Enter still work in the typing view.
    await tester.enterText(input, '1');
    await tester.tap(find.byKey(const ValueKey('hotel-final-test-enter')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Keyboard closed: the full screen is back.
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('final-test-typing-view')), findsNothing);
    expect(find.byKey(const ValueKey('hotel-final-test-run')), findsOne);
  });

  testWidgets('a closed keyboard stays closed until the box is tapped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 360);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          resizeToAvoidBottomInset: false,
          body: LevelEightFinalTestScreen(onExit: () {}, onComplete: () {}),
        ),
      ),
    );
    final run = find.byKey(const ValueKey('hotel-final-test-run'));
    final input = find.byKey(const ValueKey('hotel-final-test-input'));
    final enter = find.byKey(const ValueKey('hotel-final-test-enter'));
    bool asking() => tester.testTextInput.isVisible;
    Future<void> keyboard({required bool open}) async {
      tester.view.viewInsets = FakeViewPadding(bottom: open ? 200 : 0);
      await tester.pumpAndSettle();
    }

    await tester.tap(run);
    await tester.pumpAndSettle();
    expect(asking(), isTrue);
    await keyboard(open: true);
    expect(asking(), isTrue);

    // The phone's Back button hides the keyboard without telling the box.
    tester.testTextInput.hide();
    await keyboard(open: false);
    expect(asking(), isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(asking(), isFalse);

    // Enter sends the text without bringing it back.
    tester.widget<TextField>(input).controller!.text = '9';
    await tester.tap(enter);
    await tester.pumpAndSettle();
    expect(asking(), isFalse);

    // Tapping the box opens it, and it stays open after Enter.
    await tester.tap(input);
    await tester.pumpAndSettle();
    expect(asking(), isTrue);
    await keyboard(open: true);
    tester.widget<TextField>(input).controller!.text = '9';
    await tester.tap(enter);
    await tester.pumpAndSettle();
    expect(asking(), isTrue);

    // The keyboard's own Done key closes it for good too.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await keyboard(open: false);
    await tester.pump(const Duration(seconds: 1));
    expect(asking(), isFalse);

    // Running the program again starts typing again.
    await tester.tap(run);
    await tester.pumpAndSettle();
    expect(asking(), isTrue);
  });
}
