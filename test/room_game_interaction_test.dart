import 'package:codenect_project/data/tutorial_data.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/ui/exit_blocked_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exit requires all tutorial lessons to be completed', () {
    final game = RoomGame();

    expect(game.canExit, isFalse);
    game.completedLessons.value = Set<int>.from(
      allLessons
          .take(kLessonsRequiredToExit - 1)
          .map((lesson) => lesson.number),
    );
    expect(game.canExit, isFalse);

    game.completedLessons.value = Set<int>.from(
      allLessons.map((lesson) => lesson.number),
    );
    expect(game.canExit, isTrue);
  });

  test('a completed tutorial allows the existing exit callback', () {
    var exited = false;
    final game = RoomGame(onExitTown: () => exited = true);
    game.completedLessons.value = Set<int>.from(
      allLessons.map((lesson) => lesson.number),
    );

    game.interact('exit');

    expect(game.canExit, isTrue);
    expect(exited, isTrue);
  });

  test('overlay helpers keep uiOpen true until the last overlay is hidden', () {
    final game = RoomGame();
    game.overlays.addEntry('computer', (context, game) => const SizedBox());
    game.overlays.addEntry('trail', (context, game) => const SizedBox());

    game.showOverlay('computer');
    expect(game.uiOpen.value, isTrue);
    game.showOverlay('trail');
    game.hideOverlay('computer');
    expect(game.uiOpen.value, isTrue);
    game.hideOverlay('trail');
    expect(game.uiOpen.value, isFalse);
  });

  test('an incomplete tutorial blocks the exit with an overlay', () {
    final game = RoomGame();
    game.overlays.addEntry('exitBlocked', (context, game) => const SizedBox());

    game.interact('exit');

    expect(game.canExit, isFalse);
    expect(game.overlays.isActive('exitBlocked'), isTrue);
    expect(game.uiOpen.value, isTrue);
    game.interact('exit');
    expect(game.overlays.activeOverlays, ['exitBlocked']);
  });

  test('finishing all lessons opens the computer only on first completion', () {
    final game = RoomGame();
    for (final name in ['test', 'computer', 'trail']) {
      game.overlays.addEntry(name, (context, game) => const SizedBox());
    }
    game.completedLessons.value = Set<int>.from(
      allLessons
          .take(kLessonsRequiredToExit - 1)
          .map((lesson) => lesson.number),
    );

    game.showOverlay('test');
    game.completeLessonTest(lessonNumber: 9, score: 2);

    expect(game.canExit, isTrue);
    expect(game.overlays.isActive('computer'), isTrue);
    expect(game.overlays.isActive('trail'), isFalse);
    expect(game.overlays.isActive('test'), isFalse);
    expect(game.lessonTestScores.value[9], 2);

    game.hideOverlay('computer');
    game.showOverlay('test');
    game.completeLessonTest(lessonNumber: 1, score: 1);

    expect(game.overlays.isActive('trail'), isTrue);
    expect(game.overlays.isActive('computer'), isFalse);
    expect(game.overlays.isActive('test'), isFalse);
    expect(game.lessonTestScores.value[1], 1);
  });

  testWidgets('blocked-exit popup reflects tutorial progress', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ExitBlockedPopup(completedCount: 0, onClose: () => closed = true),
      ),
    );

    expect(find.text('GO TO THE COMPUTER FIRST'), findsOneWidget);
    expect(
      find.text(
        'Use the computer by the desk and learn the C lessons before you leave.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    expect(closed, isTrue);

    await tester.pumpWidget(
      MaterialApp(home: ExitBlockedPopup(completedCount: 3, onClose: () {})),
    );
    expect(find.text('FINISH THE LESSONS FIRST'), findsOneWidget);
    expect(
      find.textContaining('You have finished 3 of 9 lessons.'),
      findsOneWidget,
    );
  });
}
