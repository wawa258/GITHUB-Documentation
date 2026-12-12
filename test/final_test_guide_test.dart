import 'dart:math';

import 'package:codenect_project/ui/level_eight_final_test_screen.dart';
import 'package:codenect_project/ui/level_five_final_test_screen.dart';
import 'package:codenect_project/ui/level_four_final_test_screen.dart';
import 'package:codenect_project/ui/level_nine_final_test_screen.dart';
import 'package:codenect_project/ui/level_one_final_test_screen.dart';
import 'package:codenect_project/ui/level_seven_final_test_screen.dart';
import 'package:codenect_project/ui/level_six_final_test_screen.dart';
import 'package:codenect_project/ui/level_ten_final_test_screen.dart';
import 'package:codenect_project/ui/level_three_final_test_screen.dart';
import 'package:codenect_project/ui/level_two_final_test_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A player who only does what the yellow "DO THIS NOW" box says passes every
/// level's system test, also after typing nonsense first.
void main() {
  void none() {}
  final tests = <(String, String, Widget Function(VoidCallback done))>[
    (
      'level 1',
      'final-program',
      (done) => LevelOneFinalTestScreen(onExit: done),
    ),
    (
      'level 2',
      'attendance-final-test',
      (done) => LevelTwoFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 3',
      'clinic-final-test',
      (done) => LevelThreeFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 4',
      'grade-final-test',
      (done) => LevelFourFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 5',
      'library-final-test',
      (done) => LevelFiveFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 6',
      'water-final-test',
      (done) => LevelSixFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 7',
      'inventory-final-test',
      (done) => LevelSevenFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 8',
      'hotel-final-test',
      (done) => LevelEightFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 9',
      'bus-final-test',
      (done) => LevelNineFinalTestScreen(onExit: none, onComplete: done),
    ),
    (
      'level 10',
      'airplane-final-test',
      (done) => LevelTenFinalTestScreen(onExit: none, onComplete: done),
    ),
  ];

  final guideType = find.byKey(const ValueKey('final-test-guide-type'));
  final guideText = find.byKey(const ValueKey('final-test-guide-text'));

  for (final (name, prefix, build) in tests) {
    Finder part(String id) => find.byKey(ValueKey('$prefix-$id'));

    Future<void> open(WidgetTester tester, VoidCallback done) async {
      tester.view.physicalSize = const Size(800, 360);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(key: UniqueKey(), home: build(done)),
      );
      await tester.pump();
    }

    Future<void> run(WidgetTester tester) async {
      await tester.tap(part('run'));
      await tester.pump();
    }

    Future<void> type(WidgetTester tester, String value) async {
      await tester.enterText(part('input'), value);
      await tester.tap(part('enter'));
      await tester.pump();
    }

    /// Does what the box says until the test is passed; the steps it took.
    Future<int> follow(WidgetTester tester, {String? after}) async {
      final typed = <String>[];
      while (part('continue').evaluate().isEmpty) {
        final reason = '$name${after ?? ''}, then $typed';
        expect(typed.length, lessThan(70), reason: reason);
        if (guideType.evaluate().isEmpty) {
          // The program was closed: the box says to run it again.
          expect(
            tester.widget<Text>(guideText).data,
            contains('Run program'),
            reason: reason,
          );
          await run(tester);
          typed.add('run');
          continue;
        }
        final value = tester.widget<Text>(guideType).data!;
        await type(tester, value);
        typed.add(value);
      }
      return typed.length;
    }

    testWidgets('$name: the box starts with Run program and leads to a pass', (
      tester,
    ) async {
      var done = false;
      await open(tester, () => done = true);
      expect(tester.widget<Text>(guideText).data, contains('Run program'));
      expect(guideType, findsNothing);
      await run(tester);
      await follow(tester);
      expect(find.text('All tests passed!'), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
      expect(find.byKey(const ValueKey('final-test-guide')), findsNothing);
      await tester.tap(part('continue'));
      expect(done, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name: closing the program early says what is missing', (
      tester,
    ) async {
      await open(tester, none);
      await run(tester);
      for (final choice in ['5', '4']) {
        if (guideType.evaluate().isEmpty) break;
        await type(tester, choice);
      }
      // "4" or "5" closed it, whichever this menu uses.
      for (var i = 0; i < 3 && guideType.evaluate().isNotEmpty; i++) {
        await type(tester, i == 0 ? '0' : '5');
      }
      expect(
        tester.widget<Text>(guideText).data,
        contains('Still missing:'),
      );
      await follow(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name: no wrong answer can make the player stuck', (
      tester,
    ) async {
      const words = [
        '0', '1', '1', '1', '2', '2', '2', '3', '3', '3', '4', '4', '5', //
        '-1', '-3', '7', '15', '101', '102', '99', '3.5', 'x', 'X', 'p', 'A',
        'B', 'E', 'ana', 'Ana', 'BEN', 'Ana Ben', 'rosa', 'Pedro', 'lito',
        'soap', 'SUGAR', 'Sugar', '1 1', '1 2', '1,3', '2 3', '6 4', '9 9',
      ];
      for (var seed = 0; seed < 12; seed++) {
        final random = Random(seed);
        await open(tester, none);
        await run(tester);
        final typed = <String>[];
        for (var i = 0; i < 5 + seed * 3; i++) {
          if (guideType.evaluate().isEmpty) break;
          // Now and then the right thing, to get deeper into the program.
          final value = random.nextInt(3) == 0
              ? tester.widget<Text>(guideType).data!
              : words[random.nextInt(words.length)];
          typed.add(value);
          await type(tester, value);
        }
        await follow(tester, after: ' after $typed');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
