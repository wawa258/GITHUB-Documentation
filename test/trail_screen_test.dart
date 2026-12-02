import 'package:codenect_project/ui/trail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('trail unlocks lessons sequentially and opens the next lesson', (
    tester,
  ) async {
    var openedLesson = 0;
    var skipped = false;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TrailScreen(
          completed: const {},
          onOpenLesson: (number) => openedLesson = number,
          onSkip: () => skipped = true,
          onClose: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('START LESSON 1'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(8));
    await tester.tap(find.text('Variables & Types'));
    expect(openedLesson, 0);
    await tester.tap(find.text('START LESSON 1'));
    expect(openedLesson, 1);
    await tester.tap(find.text('Skip tutorial'));
    expect(skipped, isTrue);
  });

  testWidgets('trail starts the next incomplete lesson and Escape closes it', (
    tester,
  ) async {
    var closed = false;
    tester.view.physicalSize = const Size(900, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TrailScreen(
          completed: const {1},
          onOpenLesson: (_) {},
          onSkip: () {},
          onClose: () => closed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('START LESSON 2'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(7));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(closed, isTrue);
    closed = false;
    await tester.tap(find.bySemanticsLabel('Back'));
    expect(closed, isTrue);
    closed = false;
    await tester.binding.handlePopRoute();
    expect(closed, isTrue);
  });

  testWidgets('completed lessons remain reviewable and all-done is shown', (
    tester,
  ) async {
    var openedLesson = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: TrailScreen(
          completed: Set<int>.from(List<int>.generate(9, (index) => index + 1)),
          onOpenLesson: (number) => openedLesson = number,
          onSkip: () {},
          onClose: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('9 / 9 DONE'), findsOneWidget);
    expect(find.text('ALL LESSONS DONE'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(find.byIcon(Icons.check), findsNWidgets(9));
    await tester.tap(find.text('Pointers'));
    expect(openedLesson, 9);
  });
}
