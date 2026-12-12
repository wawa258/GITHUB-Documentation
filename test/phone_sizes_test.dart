import 'package:codenect_project/data/building_levels_data.dart';
import 'package:codenect_project/data/l1_t1_puzzle_data.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/models/l1_t4_progress.dart';
import 'package:codenect_project/models/level_task_progress.dart';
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
import 'package:codenect_project/ui/puzzle_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phone and tablet shapes (landscape, logical pixels): a small old phone,
/// 16:9, 20:9 and 21:9 phones, a 4:3 tablet, a nearly square foldable and a
/// 16:10 tablet.
const phoneSizes = [
  Size(568, 320),
  Size(640, 360),
  Size(800, 360),
  Size(840, 360),
  Size(1024, 768),
  Size(880, 840),
  Size(1280, 800),
];

void _none() {}

Future<void> _show(WidgetTester tester, Size size, Widget screen) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(MaterialApp(key: ValueKey(size), home: screen));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  final finalTests = <String, Widget>{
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

  testWidgets('every system test fits every phone shape', (tester) async {
    addTearDown(tester.view.reset);
    for (final size in phoneSizes) {
      for (final MapEntry(key: name, value: screen) in finalTests.entries) {
        await _show(tester, size, screen);
        expect(tester.takeException(), isNull, reason: '$name at $size');
        expect(find.text('TEST CHECKLIST'), findsOneWidget, reason: name);
      }
    }
  });

  testWidgets('puzzles fit every phone shape', (tester) async {
    addTearDown(tester.view.reset);
    final building = buildingLevels.first.tasks;
    for (final size in phoneSizes) {
      await _show(
        tester,
        size,
        PuzzleScreen<L1T2Progress>(
          data: l1T2Puzzle,
          progress: L1T2Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      );
      expect(tester.takeException(), isNull, reason: 'L1-T2 at $size');
      await _show(
        tester,
        size,
        PuzzleScreen<L1T4Progress>(
          data: l1T4Puzzle,
          progress: L1T4Progress.initial,
          onProgressChanged: (_) async {},
          onDone: () {},
        ),
      );
      expect(tester.takeException(), isNull, reason: 'L1-T4 at $size');
      for (final task in [building.first, building.last]) {
        await _show(
          tester,
          size,
          PuzzleScreen<LevelTaskProgress>(
            data: task.puzzle,
            progress: LevelTaskProgress.initial,
            onProgressChanged: (_) async {},
            onDone: () {},
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${task.puzzle.id} at $size',
        );
      }
    }
  });
}
