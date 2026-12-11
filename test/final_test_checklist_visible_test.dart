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

/// Every level's system test shows its checklist while the player tests,
/// not only after the program exits.
void _none() {}

void main() {
  final screens = <String, Widget>{
    'level 1': const LevelOneFinalTestScreen(onExit: _none),
    'level 2': const LevelTwoFinalTestScreen(onExit: _none, onComplete: _none),
    'level 3': const LevelThreeFinalTestScreen(
      onExit: _none,
      onComplete: _none,
    ),
    'level 4': const LevelFourFinalTestScreen(onExit: _none, onComplete: _none),
    'level 5': const LevelFiveFinalTestScreen(onExit: _none, onComplete: _none),
    'level 6': const LevelSixFinalTestScreen(onExit: _none, onComplete: _none),
    'level 7': const LevelSevenFinalTestScreen(
      onExit: _none,
      onComplete: _none,
    ),
    'level 8': const LevelEightFinalTestScreen(
      onExit: _none,
      onComplete: _none,
    ),
    'level 9': const LevelNineFinalTestScreen(onExit: _none, onComplete: _none),
    'level 10': const LevelTenFinalTestScreen(onExit: _none, onComplete: _none),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('$name shows the test checklist from the start', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(926, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();
      expect(find.text('TEST CHECKLIST'), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
