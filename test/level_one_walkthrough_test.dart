import 'dart:async';

import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/room_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Plays the start of Level 1 with the real game loop and movement input:
/// walk to Mia, talk, walk on, then walk to the laptop and open the test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Level 1: talk to Mia, keep moving, then open the laptop', (
    tester,
  ) async {
    final game = RoomGame();
    for (final name in ['doorTransition', 'miaDialogue', 'puzzle', 'intro']) {
      game.overlays.addEntry(name, (c, g) => const SizedBox());
    }
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: GameWidget(game: game)),
      ),
    );

    Future<void> run(int ms) async {
      for (var t = 0; t < ms; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    Future<void> hold(Vector2 direction, int ms) async {
      game.setMovementDirection(direction);
      await run(ms);
      game.setMovementDirection(Vector2.zero());
      await run(50);
    }

    // Wait for the home room to load in real time.
    for (var i = 0; i < 60; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      if (game.currentMap.value == MapNames.tutorialRoom && game.isMounted) {
        break;
      }
    }
    await run(800);
    game.inputLocked.value = false;
    game.introShown = true;

    // Enter Mia's room the way a door does.
    game.startDoorTransition(MapNames.miaRoom);
    unawaited(game.loadDoorDestination());
    for (var i = 0; i < 400; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump(const Duration(milliseconds: 16));
      if (game.currentMap.value == MapNames.miaRoom) break;
    }
    await run(300);
    game.finishDoorTransition();
    await run(800);
    expect(game.currentMap.value, MapNames.miaRoom);

    // Walk up to Mia from the spawn point.
    await hold(Vector2(0, -1), 1520);
    expect(game.nearZone.value, MapObjectIds.miaNpc);

    game.interact(MapObjectIds.miaNpc);
    await run(100);
    expect(game.overlays.isActive('miaDialogue'), isTrue);

    await game.finishMiaDialogue();
    await run(200);
    expect(game.overlays.isActive('miaDialogue'), isFalse);
    expect(game.controlsLocked, isFalse);

    // Movement works again after the talk.
    final before = game.player.position.clone();
    await hold(Vector2(-1, 0), 500);
    expect((game.player.position - before).length, greaterThan(20));

    // Walk to the laptop and open the test.
    game.player.position.setValues(160.714, 260);
    await run(100);
    await hold(Vector2(0, -1), 1640);
    expect(game.nearZone.value, MapObjectIds.miaPc);

    game.interact(MapObjectIds.miaPc);
    await run(100);
    expect(game.overlays.isActive('puzzle'), isTrue);
  });
}
