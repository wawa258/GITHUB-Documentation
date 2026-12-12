import 'package:codenect_project/data/ending_walk_data.dart';
import 'package:codenect_project/data/building_levels_data.dart';
import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/data/story_progress.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Plays the game the way a player does: through the same interact /
/// dialogue / puzzle / final test calls the buttons and overlays use.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  const finalTestOverlays = {
    5: 'levelFiveFinalTest',
    6: 'levelSixFinalTest',
    7: 'levelSevenFinalTest',
    8: 'levelEightFinalTest',
    9: 'levelNineFinalTest',
    10: 'levelTenFinalTest',
  };

  Future<void> completeFinalTest(RoomGame game, int level) => switch (level) {
    5 => game.completeLevelFiveFinalTest(),
    6 => game.completeLevelSixFinalTest(),
    7 => game.completeLevelSevenFinalTest(),
    8 => game.completeLevelEightFinalTest(),
    9 => game.completeLevelNineFinalTest(),
    10 => game.completeLevelTenFinalTest(),
    _ => throw ArgumentError(level),
  };

  for (final level in buildingLevels) {
    test('Level ${level.number} (${storyLevel(level.number).place}) can be '
        'played from the first task to the finale', () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(
        userId: 'playthrough-${level.number}',
        store: store,
      );
      await state.saveGameFlowProgress(
        GameFlowProgress(tutorialCompleted: true, lastMapName: level.mapName),
      );
      final game = RoomGame(gameState: state, enforceLevelOrder: false);
      for (final name in [
        'miaDialogue',
        'puzzle',
        'doorTransition',
        'endingCutscene',
        ...finalTestOverlays.values,
      ]) {
        game.overlays.addEntry(name, (context, game) => const SizedBox());
      }
      await game.onLoad();

      final place = level.mapName;
      for (final (index, task) in level.tasks.indexed) {
        final id = task.puzzle.id;
        // The computer waits until the manager explains the task.
        game.nearZone.value = level.pcObjectId;
        game.interact(level.pcObjectId);
        expect(game.overlays.isActive('puzzle'), isFalse, reason: id);
        expect(game.lockedDoorMessage.value, task.talkHint, reason: id);

        game.nearZone.value = level.npcObjectId;
        game.interact(level.npcObjectId);
        expect(game.activeDialogue, task.introDialogue, reason: id);
        await game.finishMiaDialogue();
        expect(game.objectiveHint.value, task.computerHint, reason: id);

        game.nearZone.value = level.pcObjectId;
        game.interact(level.pcObjectId);
        expect(game.activePuzzleId, id, reason: '$place task ${index + 1}');
        expect(game.overlays.isActive('puzzle'), isTrue, reason: id);
        expect(game.activeBuildingPuzzleData, task.puzzle, reason: id);

        // Solving the puzzle saves it as complete, like the puzzle screen.
        await game.saveBuildingTaskProgress(
          id,
          game
              .buildingTaskProgress(id)
              .copyWith(completed: true, score: task.puzzle.reward),
        );
        game.closePuzzle();
        expect(game.overlays.isActive('puzzle'), isFalse, reason: id);
      }

      // Every task done: the manager starts the final test.
      expect(game.objectiveHint.value, level.finalTestHint);
      game.nearZone.value = level.npcObjectId;
      game.interact(level.npcObjectId);
      expect(game.activeDialogue, level.finalTestIntroDialogue);
      await game.finishMiaDialogue();
      final overlay = finalTestOverlays[level.number]!;
      expect(game.overlays.isActive(overlay), isTrue);

      await completeFinalTest(game, level.number);
      expect(game.overlays.isActive(overlay), isFalse);
      expect(game.activeDialogue, level.finaleDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('miaDialogue'), isFalse);

      final userId = 'playthrough-${level.number}';
      if (level.number == storyLevels.last.number) {
        // The last level: the player is sent to the boarding gate, and the
        // ending plays when they walk into it.
        expect(game.isEndingActive, isFalse);
        expect((await store.loadJourney(userId)).gameFinished, isTrue);
        expect(game.needsBoarding, isTrue);
        expect(game.objectiveHint.value, boardingHintOn(level.mapName));
        game.interact(level.npcObjectId);
        expect(game.lockedDoorMessage.value, boardingHintOn(level.mapName));
        game.interact(MapObjectIds.endingDoor);
        expect(game.isEndingActive, isTrue);
        final results = await game.reachEnding();
        expect(results!.isDone(level.number), isTrue);
        expect((await store.loadJourney(userId)).endingWatched, isTrue);
        expect(game.needsBoarding, isFalse);
        return;
      } else {
        expect(game.isEndingActive, isFalse);
        expect((await store.loadJourney(userId)).gameFinished, isFalse);
      }

      expect(game.isLevelDone(level.number), isTrue);
      expect(game.objectiveHint.value, level.levelCompleteHint);
      game.interact(level.npcObjectId);
      expect(game.lockedDoorMessage.value, level.levelCompleteHint);

      // The progress is saved on the phone.
      final saved = await store.loadBuildingTask(
        'playthrough-${level.number}',
        level.tasks.last.puzzle.id,
      );
      expect(saved.testCompleted, isTrue);
    });
  }

  test(
    'every door in the game leads to a map that has its arrival point',
    () async {
      final game = RoomGame(startAtTown: true);
      final doors = mapTriggerRegistry.where(
        (route) => route.targetMap != null,
      );
      expect(doors, isNotEmpty);
      for (final door in doors) {
        final from = await game.loadMap(door.mapName);
        // The door object exists exactly once where it is used.
        final zones = game.interactZonesFromMap(
          from.tileMap.map,
          mapName: door.mapName,
        );
        expect(
          zones.where((zone) => zone.action == door.objectId),
          hasLength(1),
          reason: '${door.mapName} -> ${door.objectId}',
        );

        final to = await game.loadMap(door.targetMap!);
        final map = to.tileMap.map;
        final size = Offset(map.width * 32.0, map.height * 32.0);
        final Offset arrival;
        if (door.targetDoorId case final doorId?) {
          arrival = RoomGame.townDoorSpawnPointFromMap(
            map,
            doorName: doorId,
            mapName: tiledMapFileName(door.targetMap!),
          );
        } else {
          final spawn = RoomGame.playerSpawnFromMap(
            map,
            objectName: door.targetSpawnObjectId ?? MapObjectIds.townSpawn,
          );
          arrival = Offset(spawn.x, spawn.y);
        }
        final what = '${door.mapName}:${door.objectId} -> ${door.targetMap}';
        expect(arrival.dx, inInclusiveRange(0, size.dx), reason: what);
        expect(arrival.dy, inInclusiveRange(0, size.dy), reason: what);
      }
    },
  );

  test('every map the doors use can be walked into and out of', () {
    // Each map with a way in also has a way back out.
    final maps = {
      for (final route in mapTriggerRegistry)
        if (route.targetMap != null) route.targetMap!,
    };
    for (final mapName in maps) {
      expect(
        mapTriggerRegistry.any(
          (route) => route.mapName == mapName && route.targetMap != null,
        ),
        isTrue,
        reason: mapName,
      );
    }
    // All ten levels have a place, and every place opens in order.
    expect(storyLevels.map((l) => l.number), List.generate(10, (i) => i + 1));
    expect(storyLevels.every((l) => l.available), isTrue);
    expect(
      storyDoorLevels.values.toSet(),
      containsAll(<int>[1, 2, 3, 5, 6, 7, 8, 9, 10]),
    );
  });

  test('the airport follows the player like the town', () {
    expect(RoomGame.townCameraMaps, contains(MapNames.airport));
    expect(RoomGame.townCameraMaps, contains(MapNames.town));
  });
}
