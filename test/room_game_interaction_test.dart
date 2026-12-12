import 'dart:math' as math;

import 'package:flame/cache.dart';
import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart' hide Text;
import 'package:codenect_project/data/tutorial_data.dart';
import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/data/building_levels_data.dart';
import 'package:codenect_project/data/townsfolk_data.dart';
import 'package:codenect_project/data/l1_t1_dialogue.dart';
import 'package:codenect_project/data/l1_t2_dialogue.dart';
import 'package:codenect_project/data/l1_t3_dialogue.dart';
import 'package:codenect_project/data/l1_t4_dialogue.dart';
import 'package:codenect_project/data/l1_t5_dialogue.dart';
import 'package:codenect_project/data/intro_dialogue.dart' as intro_data;
import 'package:codenect_project/data/l2_t1_dialogue.dart';
import 'package:codenect_project/data/l2_t1_puzzle_data.dart';
import 'package:codenect_project/data/l2_t2_dialogue.dart';
import 'package:codenect_project/data/l2_t2_puzzle_data.dart';
import 'package:codenect_project/data/l2_t3_dialogue.dart';
import 'package:codenect_project/data/l2_t3_puzzle_data.dart';
import 'package:codenect_project/data/l2_t4_dialogue.dart';
import 'package:codenect_project/data/l2_t4_puzzle_data.dart';
import 'package:codenect_project/data/l2_t5_dialogue.dart';
import 'package:codenect_project/data/l2_t5_puzzle_data.dart';
import 'package:codenect_project/data/l3_t1_dialogue.dart';
import 'package:codenect_project/data/l3_t1_puzzle_data.dart';
import 'package:codenect_project/data/l3_t2_dialogue.dart';
import 'package:codenect_project/data/l3_t2_puzzle_data.dart';
import 'package:codenect_project/data/l3_t3_dialogue.dart';
import 'package:codenect_project/data/l3_t3_puzzle_data.dart';
import 'package:codenect_project/data/l3_t4_dialogue.dart';
import 'package:codenect_project/data/l3_t4_puzzle_data.dart';
import 'package:codenect_project/data/l3_t5_dialogue.dart';
import 'package:codenect_project/data/l3_t5_puzzle_data.dart';
import 'package:codenect_project/data/l3_t6_dialogue.dart';
import 'package:codenect_project/data/l3_t6_puzzle_data.dart';
import 'package:codenect_project/data/l3_final_test_dialogue.dart';
import 'package:codenect_project/data/l4_final_test_dialogue.dart';
import 'package:codenect_project/data/l4_t1_dialogue.dart';
import 'package:codenect_project/data/l4_t1_puzzle_data.dart';
import 'package:codenect_project/data/l4_t2_dialogue.dart';
import 'package:codenect_project/data/l4_t2_puzzle_data.dart';
import 'package:codenect_project/data/l4_t3_dialogue.dart';
import 'package:codenect_project/data/l4_t3_puzzle_data.dart';
import 'package:codenect_project/data/l4_t4_dialogue.dart';
import 'package:codenect_project/data/l4_t4_puzzle_data.dart';
import 'package:codenect_project/data/l4_t5_dialogue.dart';
import 'package:codenect_project/data/l4_t5_puzzle_data.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/l1_t1_progress.dart';
import 'package:codenect_project/models/l1_t2_progress.dart';
import 'package:codenect_project/models/l1_t3_progress.dart';
import 'package:codenect_project/models/l1_t4_progress.dart';
import 'package:codenect_project/models/l1_t5_progress.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/townsfolk.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:codenect_project/ui/exit_blocked_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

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

  test(
    'the HUD star shows the player\'s points, not one task\'s score',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'hud-score-test', store: store);
      final game = RoomGame(gameState: state);

      // A task's own saved score is not points.
      await game.saveLevelOneProgress(
        const L1T1Progress(completed: true, score: 1000, attempts: 3),
      );
      await game.persistProgress();
      await game.refreshPoints();
      expect(game.totalPoints.value, 0);
      expect((await state.loadL1T1()).score, 1000);

      // Level 1 done with 2 wrong answers: 100 - 2 x 10. Tutorial: 100.
      await state.saveL1T5(const L1T5Progress(completed: true, attempts: 1));
      await state.saveGameFlowProgress(
        const GameFlowProgress(tutorialCompleted: true),
      );
      await game.refreshPoints();
      expect(game.totalPoints.value, 180);
    },
  );

  test(
    'a completed tutorial exit starts one bus transition and locks input',
    () async {
      final transition = MapTransitionConfig(
        videoPath: 'assets/videos/cutscene.mp4',
        nextMapName: MapNames.town,
      );
      final game = RoomGame(exitTransition: transition);
      game.overlays.addEntry(
        'mapTransition',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();
      game.completedLessons.value = Set<int>.from(
        allLessons.map((lesson) => lesson.number),
      );

      game.interact(MapObjectIds.tutorialExit);
      game.interact(MapObjectIds.tutorialExit);
      game.setMovementDirection(Vector2(1, 0));

      expect(game.activeTransition?.videoPath, transition.videoPath);
      expect(game.activeTransition?.nextMapName, MapNames.town);
      expect(game.activeTransition?.spawnObjectName, MapObjectIds.townSpawn);
      expect(game.activeTransition?.marksBusVideoSeen, isTrue);
      expect(game.isMapTransitionActive, isTrue);
      expect(game.inputLocked.value, isTrue);
      expect(game.uiOpen.value, isTrue);
      expect(game.movementDirection.length, 0);
      expect(game.overlays.activeOverlays, ['mapTransition']);
    },
  );

  test('a previously seen bus video is skipped on tutorial replay', () async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    final state = GameState(userId: 'seen-bus-test', store: store);
    await state.saveGameFlowProgress(
      const GameFlowProgress(
        tutorialCompleted: true,
        busVideoSeen: true,
        lastMapName: MapNames.tutorialRoom,
      ),
    );
    final game = RoomGame(gameState: state);
    game.overlays.addEntry(
      'doorTransition',
      (context, game) => const SizedBox(),
    );
    await game.onLoad();

    game.interact(MapObjectIds.tutorialExit);

    expect(game.activeTransition, isNull);
    expect(game.isMapTransitionActive, isFalse);
    expect(game.overlays.isActive('doorTransition'), isTrue);
    expect(game.inputLocked.value, isTrue);
  });

  test(
    'town map assets and its spawn marker load from the bundled map',
    () async {
      final game = RoomGame();
      final tiled = await game.loadMap('town');
      final map = tiled.tileMap.map;

      expect(tiledMapFileName(MapNames.town), 'town_new.tmx');
      expect(
        map.tilesets.map((tileset) => tileset.firstGid),
        containsAll([
          1,
          1065,
          1257,
          1449,
          1461,
          1605,
          1713,
          2777,
          2969,
          3017,
          3065,
          3113,
        ]),
      );
      for (final layer in map.layers.whereType<TileLayer>()) {
        expect(
          layer.visible,
          isTrue,
          reason: 'Layer "${layer.name}" is visible.',
        );
        expect(
          layer.data!.every((rawGid) {
            final gid = rawGid & 0x1fffffff;
            return gid == 0 ||
                map.tilesets.any((tileset) {
                  final firstGid = tileset.firstGid;
                  final tileCount = tileset.tileCount;
                  return firstGid != null &&
                      tileCount != null &&
                      gid >= firstGid &&
                      gid < firstGid + tileCount;
                });
          }),
          isTrue,
          reason: 'Town layer "${layer.name}" must use valid tile IDs.',
        );
      }

      expect(
        RoomGame.playerSpawnFromMap(map, mapName: 'town_new.tmx'),
        Vector2(334, 390),
      );
      final playerLayer = map.layers.whereType<ObjectGroup>().singleWhere(
        (layer) => layer.name == 'player',
      );
      final collisionLayer = map.layers.whereType<ObjectGroup>().singleWhere(
        (layer) => layer.name == 'collision',
      );
      expect(
        playerLayer.objects.any(
          (object) => object.name == MapObjectIds.townSpawn,
        ),
        isTrue,
      );
      expect(
        collisionLayer.objects.any(
          (object) => object.name == MapObjectIds.townSpawn,
        ),
        isFalse,
      );
      final doorsLayer = map.layers.whereType<ObjectGroup>().singleWhere(
        (layer) => layer.name == 'doors',
      );
      expect(
        doorsLayer.objects.map((object) => object.name).toSet(),
        containsAll([
          MapObjectIds.door1,
          MapObjectIds.door2,
          MapObjectIds.door3,
          MapObjectIds.playerDoor,
          MapObjectIds.schoolDoor,
          MapObjectIds.libraryDoor,
          MapObjectIds.clinicDoor,
        ]),
      );
      expect(
        RoomGame.townDoor1SpawnPointFromMap(map),
        const Offset(754.341, 1456.93),
      );
      expect(
        RoomGame.townDoorSpawnPointFromMap(
          map,
          doorName: MapObjectIds.playerDoor,
        ),
        const Offset(535.755, 791.542),
      );
      expect(RoomGame.collisionBoundsFromMap(map), isNotEmpty);
      expect(
        map.layers.whereType<ObjectGroup>().every((layer) => !layer.visible),
        isTrue,
      );
    },
  );

  test('clinic door enters Clinic_map and its exit returns to town', () async {
    final game = RoomGame(startAtTown: true, enforceLevelOrder: false);
    game.overlays.addEntry(
      'doorTransition',
      (context, game) => const SizedBox(),
    );
    await game.onLoad();

    final clinicMap = await game.loadMap(MapNames.clinic);
    expect(tiledMapFileName(MapNames.clinic), 'Clinic_map.tmx');
    expect(
      RoomGame.playerSpawnFromMap(
        clinicMap.tileMap.map,
        objectName: MapObjectIds.spawnPoint,
        mapName: tiledMapFileName(MapNames.clinic),
      ),
      Vector2(256, 484.667),
    );

    final clinicEntry = mapTriggerRegistry.singleWhere(
      (route) =>
          route.mapName == MapNames.town &&
          route.objectId == MapObjectIds.clinicDoor,
    );
    expect(clinicEntry.targetMap, MapNames.clinic);
    expect(clinicEntry.targetSpawnObjectId, MapObjectIds.spawnPoint);
    game.interact(MapObjectIds.clinicDoor);
    expect(game.overlays.isActive('doorTransition'), isTrue);

    final clinicExit = mapTriggerRegistry.singleWhere(
      (route) =>
          route.mapName == MapNames.clinic &&
          route.objectId == MapObjectIds.clinicExit,
    );
    expect(clinicExit.targetMap, MapNames.town);
    expect(clinicExit.targetDoorId, MapObjectIds.clinicDoor);
    expect(
      game
          .interactZonesFromMap(clinicMap.tileMap.map, mapName: MapNames.clinic)
          .map((zone) => zone.action),
      contains(MapObjectIds.clinicExit),
    );

    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    final state = GameState(userId: 'clinic-door-test', store: store);
    await state.saveGameFlowProgress(
      const GameFlowProgress(
        tutorialCompleted: true,
        lastMapName: MapNames.clinic,
      ),
    );
    final clinicGame = RoomGame(gameState: state);
    clinicGame.overlays.addEntry(
      'doorTransition',
      (context, game) => const SizedBox(),
    );
    await clinicGame.onLoad();
    expect(clinicGame.activeMapName, MapNames.clinic);
    clinicGame.interact(MapObjectIds.clinicExit);
    expect(clinicGame.isDoorTransitionActive, isTrue);
  });

  test(
    'Dr. Reyes unlocks L3-T1 through L3-T6 from the clinic computer',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'clinic-l3-t1-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          lastMapName: MapNames.clinic,
        ),
      );
      final game = RoomGame(gameState: state);
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('puzzle', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'levelThreeFinalTest',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();
      game.onGameResize(Vector2(640, 360));

      final doctor = game.world.children.whereType<FacingCharacter>().single;
      final zones = game.world.children.whereType<InteractZone>();
      final doctorZone = zones.singleWhere(
        (zone) => zone.action == MapObjectIds.clinicNpc,
      );
      final computerZone = zones.singleWhere(
        (zone) => zone.action == MapObjectIds.clinicComputer,
      );
      expect(doctorZone.activateOnTouch, isFalse);
      expect(computerZone.activateOnTouch, isFalse);

      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, isNull);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, isNull);

      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      expect(game.nearZone.value, MapObjectIds.clinicNpc);
      expect(game.interactionButtonPosition.value, isNotNull);
      final expectedButtonWorldPosition =
          doctorZone.position + Vector2(doctorZone.size.x / 2, -8);
      final expectedButtonPosition =
          Vector2(640, 360) / 2 +
          (expectedButtonWorldPosition - game.camera.viewfinder.position) *
              game.camera.viewfinder.zoom;
      // Rounded to whole screen pixels.
      expect(
        game.interactionButtonPosition.value!.dx,
        expectedButtonPosition.x.roundToDouble(),
      );
      expect(
        game.interactionButtonPosition.value!.dy,
        expectedButtonPosition.y.roundToDouble(),
      );
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      expect(game.nearZone.value, MapObjectIds.clinicComputer);
      computerZone.onCollisionEnd(game.player);
      expect(game.nearZone.value, MapObjectIds.clinicNpc);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, isNull);
      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T1TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T1IntroDialogue);
      expect(doctor.facingRow, 2);

      await game.finishMiaDialogue();
      expect(game.levelThreeClinicProgress.introSeen, isTrue);
      expect((await state.loadL3T1()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T1GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T1Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);

      await game.saveLevelThreeClinicProgress(
        game.levelThreeClinicProgress.copyWith(
          completed: true,
          score: l3T1Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T1()).completed, isTrue);
      expect(game.objectiveHint.value, l3T2TalkToDoctorHint);

      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T2TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T2IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeClinicTask2Progress.introSeen, isTrue);
      expect((await state.loadL3T2()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T2GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T2Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelThreeClinicTask2Progress(
        game.levelThreeClinicTask2Progress.copyWith(
          completed: true,
          score: l3T2Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T2()).completed, isTrue);
      expect(game.objectiveHint.value, l3T3TalkToDoctorHint);

      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T3TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T3IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeClinicTask3Progress.introSeen, isTrue);
      expect((await state.loadL3T3()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T3GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T3Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelThreeClinicTask3Progress(
        game.levelThreeClinicTask3Progress.copyWith(
          completed: true,
          score: l3T3Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T3()).completed, isTrue);
      await game.saveLevelThreeClinicProgress(
        game.levelThreeClinicProgress.copyWith(score: l3T1Puzzle.reward),
      );
      expect((await state.loadL3T2()).completed, isTrue);
      expect((await state.loadL3T3()).completed, isTrue);
      expect(game.objectiveHint.value, l3T4TalkToDoctorHint);

      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T4TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T4IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeClinicTask4Progress.introSeen, isTrue);
      expect((await state.loadL3T4()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T4GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T4Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelThreeClinicTask4Progress(
        game.levelThreeClinicTask4Progress.copyWith(
          completed: true,
          score: l3T4Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T4()).completed, isTrue);
      expect(game.objectiveHint.value, l3T5TalkToDoctorHint);

      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T5TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T5IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeClinicTask5Progress.introSeen, isTrue);
      expect((await state.loadL3T5()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T5GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T5Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelThreeClinicTask5Progress(
        game.levelThreeClinicTask5Progress.copyWith(
          completed: true,
          score: l3T5Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T5()).completed, isTrue);
      expect(game.objectiveHint.value, l3T6TalkToDoctorHint);

      game.interact(MapObjectIds.clinicComputer);
      expect(game.lockedDoorMessage.value, l3T6TalkToDoctorFirstMessage);
      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3T6IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeClinicTask6Progress.introSeen, isTrue);
      expect((await state.loadL3T6()).introSeen, isTrue);
      expect(game.objectiveHint.value, l3T6GoToComputerHint);

      doctorZone.onCollisionEnd(game.player);
      computerZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicComputer);
      expect(game.activePuzzleId, l3T6Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelThreeClinicTask6Progress(
        game.levelThreeClinicTask6Progress.copyWith(
          completed: true,
          score: l3T6Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL3T6()).completed, isTrue);
      expect(game.objectiveHint.value, l3FinalTestHint);

      computerZone.onCollisionEnd(game.player);
      doctorZone.onCollisionStart(<Vector2>{}, game.player);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.activeDialogue, l3FinalTestIntroDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('levelThreeFinalTest'), isTrue);

      await game.completeLevelThreeFinalTest();
      expect((await state.loadL3T6()).testCompleted, isTrue);
      expect(game.activeDialogue, l3FinaleDialogue);
      await game.finishMiaDialogue();
      expect(game.activeDialogue, isNull);
      expect(game.objectiveHint.value, l3LevelCompleteHint);
      game.interact(MapObjectIds.clinicNpc);
      expect(game.lockedDoorMessage.value, l3LevelCompleteHint);
    },
  );

  test(
    'library door enters Library_map and its exit returns to town',
    () async {
      final game = RoomGame(startAtTown: true, enforceLevelOrder: false);
      game.overlays.addEntry(
        'doorTransition',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();

      final libraryMap = await game.loadMap(MapNames.library);
      expect(tiledMapFileName(MapNames.library), 'Library_map.tmx');
      expect(
        RoomGame.playerSpawnFromMap(
          libraryMap.tileMap.map,
          objectName: MapObjectIds.spawnPoint,
          mapName: tiledMapFileName(MapNames.library),
        ),
        Vector2(254, 602),
      );

      final libraryEntry = mapTriggerRegistry.singleWhere(
        (route) =>
            route.mapName == MapNames.town &&
            route.objectId == MapObjectIds.libraryDoor,
      );
      expect(libraryEntry.targetMap, MapNames.library);
      expect(libraryEntry.targetSpawnObjectId, MapObjectIds.spawnPoint);
      game.interact(MapObjectIds.libraryDoor);
      expect(game.overlays.isActive('doorTransition'), isTrue);

      final libraryExit = mapTriggerRegistry.singleWhere(
        (route) =>
            route.mapName == MapNames.library &&
            route.objectId == MapObjectIds.libraryExit,
      );
      expect(libraryExit.targetMap, MapNames.town);
      expect(libraryExit.targetDoorId, MapObjectIds.libraryDoor);
      expect(
        game
            .interactZonesFromMap(
              libraryMap.tileMap.map,
              mapName: MapNames.library,
            )
            .map((zone) => zone.action),
        contains(MapObjectIds.libraryExit),
      );

      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'library-door-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          lastMapName: MapNames.library,
        ),
      );
      final libraryGame = RoomGame(gameState: state);
      libraryGame.overlays.addEntry(
        'doorTransition',
        (context, game) => const SizedBox(),
      );
      await libraryGame.onLoad();
      expect(libraryGame.activeMapName, MapNames.library);
      libraryGame.interact(MapObjectIds.libraryExit);
      expect(libraryGame.isDoorTransitionActive, isTrue);
    },
  );

  test('town foreground layers render above the player layer', () async {
    final game = RoomGame(startAtTown: true);
    await game.onLoad();

    final maps = game.world.children.whereType<TiledComponent>().toList();
    expect(maps, hasLength(2));

    final foreground = maps.singleWhere((component) => component.priority == 2);
    final lowerMap = maps.singleWhere((component) => component.priority == 0);
    expect(
      foreground.tileMap.map.layers
          .where((layer) => layer.name.startsWith('above_'))
          .every((layer) => layer.visible),
      isTrue,
    );
    expect(
      foreground.tileMap.map.layers
          .where((layer) => layer.name.startsWith('above_'))
          .whereType<TileLayer>()
          .any((layer) => layer.data!.any((gid) => gid != 0)),
      isTrue,
    );
    expect(
      lowerMap.tileMap.map.layers
          .where((layer) => layer.name.startsWith('above_'))
          .every((layer) => !layer.visible),
      isTrue,
    );
    expect(
      foreground.tileMap.map.layers
          .where((layer) => !layer.name.startsWith('above_'))
          .every((layer) => !layer.visible),
      isTrue,
    );
  });

  group('townsfolk', () {
    test(
      'people walk the town and campus, chat, and stay off obstacles',
      () async {
        final game = RoomGame(
          startAtTown: true,
          townsfolkRandom: math.Random(7),
        );
        await game.onLoad();
        final crowd = game.townCrowd!;
        expect(crowd.people, hasLength(townsfolkOn(MapNames.town).length));
        expect(crowd.people, hasLength(19));
        expect(
          crowd.people.where((p) => p.info.area == TownArea.campus),
          hasLength(9),
        );
        for (final person in crowd.people) {
          expect(person.grid.isWalkable(person.cell), isTrue);
          expect(
            (person.feet - person.info.home).distance,
            lessThan(24),
            reason: '${person.info.id} starts at home',
          );
          expect(person.wanderCells, isNotEmpty, reason: person.info.id);
          expect(person.talkZone != null, person.info.talkable);
        }

        final farthest = {for (final p in crowd.people) p: 0.0};
        final jun = crowd.byId('jun')!;
        final junCorners = <int>{};
        var overlaps = 0;
        for (var i = 0; i < 2400; i++) {
          crowd.step(0.05);
          for (final person in crowd.people) {
            expect(
              person.grid.isWalkable(person.cell),
              isTrue,
              reason: '${person.info.id} at ${person.feet}',
            );
            final moved = (person.feet - person.info.home).distance;
            if (moved > farthest[person]!) farthest[person] = moved;
            for (final other in crowd.people) {
              if (identical(other, person)) continue;
              if (person.footBounds.deflate(2).overlaps(other.footBounds)) {
                overlaps++;
              }
            }
          }
          final route = jun.info.route!;
          for (var c = 0; c < route.length; c++) {
            if ((jun.feet - route[c]).distance < 12) junCorners.add(c);
          }
        }
        expect(crowd.chatsStarted, greaterThan(2));
        expect(
          farthest.values.where((d) => d > 48).length,
          greaterThanOrEqualTo(12),
        );
        expect(junCorners, hasLength(jun.info.route!.length));
        expect(overlaps, 0);
      },
    );

    test('every other map with townsfolk gets its own people', () async {
      final game = RoomGame(startAtTown: true);
      final expected = {
        MapNames.airport: 4,
        MapNames.schoolInterior: 4,
        MapNames.clinic: 2,
        MapNames.library: 2,
        MapNames.store: 2,
        MapNames.hotel: 2,
        MapNames.waterStation: 2,
        MapNames.busStation: 2,
        MapNames.airportTerminal: 3,
      };
      expect(townsfolk, hasLength(42));
      for (final MapEntry(key: mapName, value: count) in expected.entries) {
        final loaded = await game.loadMap(mapName);
        final map = loaded.tileMap.map;
        final crowd = await TownCrowd.load(
          images: Images(prefix: 'assets/sprites/'),
          mapName: mapName,
          mapSize: Size(map.width * 32.0, map.height * 32.0),
          obstacles: RoomGame.townsfolkObstacles(
            map,
            RoomGame.collisionBoundsFromMap(map),
          ),
          noLoiter: RoomGame.townsfolkNoLoiterAreas(map),
          random: math.Random(5),
        );
        expect(crowd.people, hasLength(count), reason: mapName);
        final farthest = {for (final p in crowd.people) p: 0.0};
        var overlaps = 0;
        for (var i = 0; i < 1200; i++) {
          crowd.step(0.05);
          for (final person in crowd.people) {
            expect(
              person.grid.isWalkable(person.cell),
              isTrue,
              reason: '${person.info.id} at ${person.feet} on $mapName',
            );
            final moved = (person.feet - person.info.home).distance;
            if (moved > farthest[person]!) farthest[person] = moved;
            for (final other in crowd.people) {
              if (!identical(other, person) &&
                  person.footBounds.deflate(2).overlaps(other.footBounds)) {
                overlaps++;
              }
            }
          }
        }
        expect(overlaps, 0, reason: mapName);
        for (final entry in farthest.entries) {
          expect(
            entry.value,
            greaterThan(32),
            reason: '${entry.key.info.id} walks around on $mapName',
          );
        }
      }
    });

    test('TALK opens what the person says without touching progress', () async {
      final game = RoomGame(startAtTown: true, townsfolkRandom: math.Random(3));
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();
      final crowd = game.townCrowd!;
      final paolo = crowd.byId('student_paolo')!;
      final zone = paolo.talkZone! as InteractZone;

      // Too far away: nothing happens.
      game.interact(paolo.info.objectId);
      expect(game.overlays.isActive('miaDialogue'), isFalse);

      game.player.position = paolo.position + Vector2(26, 0);
      zone.onCollisionStart(<Vector2>{}, game.player);
      expect(game.nearZone.value, 'townsfolk:student_paolo');
      crowd.step(0.05);
      expect(paolo.mode, TownspersonMode.attentive);
      expect(paolo.facingRow, 2, reason: 'looks right, at the player');

      game.interact(paolo.info.objectId);
      expect(game.overlays.isActive('miaDialogue'), isTrue);
      expect(game.activeDialogue, paolo.info.talks.first);
      expect(paolo.mode, TownspersonMode.talking);

      await game.finishMiaDialogue();
      expect(game.overlays.isActive('miaDialogue'), isFalse);
      expect(game.inputLocked.value, isFalse);
      expect(paolo.mode, TownspersonMode.idle);
      expect(game.levelOneProgress.introSeen, isFalse);

      game.interact(paolo.info.objectId);
      expect(game.activeDialogue, paolo.info.talks[1]);
      game.cancelMiaDialogue();
      expect(game.overlays.isActive('miaDialogue'), isFalse);

      // Someone in a hurry has no TALK zone.
      expect(crowd.byId('student_miguel')!.talkZone, isNull);
    });
  });

  group('new maps', () {
    test(
      'town, store, water station, airport and hotel doors connect',
      () async {
        final game = RoomGame(startAtTown: true, enforceLevelOrder: false);
        game.overlays.addEntry(
          'doorTransition',
          (context, game) => const SizedBox(),
        );
        await game.onLoad();
        final town = await game.loadMap(MapNames.town);
        final townSpawns = RoomGame.townDoorSpawnPointsFromMap(
          town.tileMap.map,
        );

        for (final (mapName, exitId) in [
          (MapNames.store, MapObjectIds.interiorExit),
          (MapNames.waterStation, MapObjectIds.interiorExit),
          (MapNames.airport, MapObjectIds.airportTownRoad),
          (MapNames.hotel, MapObjectIds.interiorExit),
          (MapNames.busStation, MapObjectIds.interiorExit),
          (MapNames.airportTerminal, MapObjectIds.interiorExit),
        ]) {
          final loaded = await game.loadMap(mapName);
          final map = loaded.tileMap.map;
          final mapSize = Vector2(map.width * 32.0, map.height * 32.0);
          // Arranged like the town: tall objects have above_ layers.
          expect(
            map.layers.map((layer) => layer.name),
            contains(startsWith('above_')),
            reason: mapName,
          );
          expect(RoomGame.collisionBoundsFromMap(map), isNotEmpty);
          final spawn = RoomGame.playerSpawnFromMap(
            map,
            objectName: mapObjectMaps[mapName]!.spawnObjectId,
          );
          expect(spawn.x, inInclusiveRange(0, mapSize.x));
          expect(spawn.y, inInclusiveRange(0, mapSize.y));
          final exit = game
              .interactZonesFromMap(map, mapName: mapName)
              .singleWhere((zone) => zone.action == exitId);
          // The exit can be reached from inside the map.
          expect(exit.position.y, lessThan(mapSize.y));
          expect(exit.position.y + exit.size.y, greaterThan(0));
          final route = mapTriggerRegistry.singleWhere(
            (route) => route.mapName == mapName && route.objectId == exitId,
          );
          if (route.targetMap == MapNames.town) {
            final back = townSpawns[route.targetDoorId]!;
            expect(back.dx, inInclusiveRange(0, 1600 - 32));
            expect(back.dy, inInclusiveRange(0, 1600 - 32));
          }
        }

        // The road out of town is on the bottom edge: coming back from the
        // airport puts the player just above it, inside the town.
        expect(townSpawns[MapObjectIds.airportRoad]!.dy, lessThan(1600 - 32));

        for (final door in [
          MapObjectIds.door3,
          MapObjectIds.waterStationDoor,
          MapObjectIds.airportRoad,
          MapObjectIds.busStationDoor,
        ]) {
          expect(
            mapTriggerRegistry
                .singleWhere(
                  (route) =>
                      route.mapName == MapNames.town && route.objectId == door,
                )
                .action,
            MapTriggerAction.townDoor,
          );
        }
        game.interact(MapObjectIds.door3);
        expect(game.overlays.isActive('doorTransition'), isTrue);
      },
    );

    test(
      'leaving the hotel puts the player at the airport hotel door',
      () async {
        final game = RoomGame(startAtTown: true);
        final airport = await game.loadMap(MapNames.airport);
        final back = RoomGame.townDoorSpawnPointFromMap(
          airport.tileMap.map,
          doorName: MapObjectIds.hotelDoor,
          mapName: 'Airport_map.tmx',
        );
        // Just below the hotel door at (103.3, 136), 40 x 9.7 in Tiled.
        expect(back.dx, closeTo(103.3 + (40 - 32) / 2, 1));
        expect(back.dy, closeTo(136 + 9.7 + 8, 1));
        final hotelExit = mapTriggerRegistry.singleWhere(
          (route) =>
              route.mapName == MapNames.hotel &&
              route.objectId == MapObjectIds.interiorExit,
        );
        expect(hotelExit.targetMap, MapNames.airport);
        expect(hotelExit.targetDoorId, MapObjectIds.hotelDoor);
      },
    );

    test('the bus station and the terminal lead back to their doors', () async {
      final game = RoomGame(startAtTown: true);
      final town = await game.loadMap(MapNames.town);
      final busDoor = RoomGame.townDoorSpawnPointsFromMap(
        town.tileMap.map,
      )[MapObjectIds.busStationDoor]!;
      // Just below the door at the back of the waiting area.
      expect(busDoor.dx, closeTo(456 + (110.5 - 32) / 2, 1));
      expect(busDoor.dy, greaterThan(182));
      final airport = await game.loadMap(MapNames.airport);
      final terminalDoor = RoomGame.townDoorSpawnPointFromMap(
        airport.tileMap.map,
        doorName: MapObjectIds.airportTerminalDoor,
        mapName: 'Airport_map.tmx',
      );
      expect(terminalDoor.dy, greaterThan(476));
      for (final (mapName, back, door) in [
        (MapNames.busStation, MapNames.town, MapObjectIds.busStationDoor),
        (
          MapNames.airportTerminal,
          MapNames.airport,
          MapObjectIds.airportTerminalDoor,
        ),
      ]) {
        final exit = mapTriggerRegistry.singleWhere(
          (route) =>
              route.mapName == mapName &&
              route.objectId == MapObjectIds.interiorExit,
        );
        expect(exit.targetMap, back);
        expect(exit.targetDoorId, door);
        final entry = mapTriggerRegistry.singleWhere(
          (route) => route.mapName == back && route.objectId == door,
        );
        expect(entry.action, MapTriggerAction.townDoor);
        expect(entry.targetMap, mapName);
      }
    });

    test('indoors the camera stays close to the player', () {
      // A phone held sideways, in the 16 x 20 tile library.
      final zoom = RoomGame.closeCameraZoomFor(
        viewportSize: Vector2(844, 390),
        mapSize: Vector2(16 * 32, 20 * 32),
      );
      final tilesHigh = 390 / zoom / 32;
      expect(tilesHigh, closeTo(RoomGame.closeCameraTilesHigh, 0.01));
      // Closer than the old "whole room, a bit closer" view.
      final oldZoom =
          math.min(844 / (512 * 1.1), 390 / (640 * 1.1)) *
          RoomGame.closeCameraZoom;
      expect(zoom, greaterThan(oldZoom * 1.5));
    });

    test('every computer has a "!" marker', () async {
      final game = RoomGame(startAtTown: true);
      for (final (mapName, pcId) in [
        (MapNames.library, MapObjectIds.libraryPc),
        (MapNames.store, MapObjectIds.storePc),
        (MapNames.waterStation, MapObjectIds.waterStationPc),
        (MapNames.hotel, MapObjectIds.hotelPc),
        (MapNames.clinic, MapObjectIds.clinicComputer),
        (MapNames.busStation, MapObjectIds.busStationPc),
        (MapNames.airportTerminal, MapObjectIds.airportTerminalPc),
      ]) {
        final loaded = await game.loadMap(mapName);
        final zones = game.interactZonesFromMap(
          loaded.tileMap.map,
          mapName: mapName,
        );
        final pc = zones.singleWhere((zone) => zone.action == pcId);
        expect(pc.taskMarker, isNotNull, reason: mapName);
        // No task is waiting on these computers at the start.
        expect(pc.taskMarker!.visible, isFalse, reason: mapName);
        expect(
          zones
              .where((zone) => zone.action == MapObjectIds.interiorExit)
              .every((zone) => zone.taskMarker == null),
          isTrue,
        );
      }
    });

    test('building maps expose their manager and task computer', () async {
      final game = RoomGame(startAtTown: true);
      for (final (mapName, npcId, pcId) in [
        (MapNames.library, MapObjectIds.libraryNpc, MapObjectIds.libraryPc),
        (
          MapNames.waterStation,
          MapObjectIds.waterStationNpc,
          MapObjectIds.waterStationPc,
        ),
        (MapNames.store, MapObjectIds.storeNpc, MapObjectIds.storePc),
        (MapNames.hotel, MapObjectIds.hotelNpc, MapObjectIds.hotelPc),
        (
          MapNames.busStation,
          MapObjectIds.busStationNpc,
          MapObjectIds.busStationPc,
        ),
        (
          MapNames.airportTerminal,
          MapObjectIds.airportTerminalNpc,
          MapObjectIds.airportTerminalPc,
        ),
      ]) {
        final loaded = await game.loadMap(mapName);
        final actions = game
            .interactZonesFromMap(loaded.tileMap.map, mapName: mapName)
            .map((zone) => zone.action);
        expect(actions, contains(npcId), reason: mapName);
        expect(actions, contains(pcId), reason: mapName);
        expect(
          mapTriggerRegistry.any(
            (route) =>
                route.mapName == mapName &&
                route.objectId == npcId &&
                route.action == MapTriggerAction.buildingNpc,
          ),
          isTrue,
          reason: mapName,
        );
        expect(
          mapTriggerRegistry.any(
            (route) =>
                route.mapName == mapName &&
                route.objectId == pcId &&
                route.action == MapTriggerAction.buildingPc,
          ),
          isTrue,
          reason: mapName,
        );
      }
    });

    test('each building manager unlocks that level first puzzle', () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);

      for (final level in buildingLevels) {
        final state = GameState(
          userId: 'building-level-${level.number}',
          store: store,
        );
        await state.saveGameFlowProgress(
          GameFlowProgress(tutorialCompleted: true, lastMapName: level.mapName),
        );
        final game = RoomGame(gameState: state)
          ..overlays.addEntry(
            'miaDialogue',
            (context, game) => const SizedBox(),
          )
          ..overlays.addEntry('puzzle', (context, game) => const SizedBox());
        await game.onLoad();

        game.nearZone.value = level.npcObjectId;
        game.interact(level.npcObjectId);
        expect(game.activeDialogue, isNotNull, reason: level.mapName);
        await game.finishMiaDialogue();

        game.nearZone.value = level.pcObjectId;
        game.interact(level.pcObjectId);
        expect(
          game.activePuzzleId,
          level.tasks.first.puzzle.id,
          reason: level.mapName,
        );
        game.closePuzzle();
      }
    });

    test('library dialogue unlocks its first puzzle and persists', () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'level-five-interaction', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          lastMapName: MapNames.library,
        ),
      );
      final game = RoomGame(gameState: state);
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('puzzle', (context, game) => const SizedBox());
      await game.onLoad();

      game.nearZone.value = MapObjectIds.libraryNpc;
      game.interact(MapObjectIds.libraryNpc);
      expect(game.activeDialogue, isNotNull);
      await game.finishMiaDialogue();
      expect((await state.loadBuildingTask('L5-T1')).introSeen, isTrue);

      game.nearZone.value = MapObjectIds.libraryPc;
      game.interact(MapObjectIds.libraryPc);
      expect(game.activePuzzleId, 'L5-T1');
      expect(game.isPuzzleOverlayActive, isTrue);
    });
  });

  test('town map shows the whole town, the player and the places', () async {
    final game = RoomGame(startAtTown: true);
    await game.onLoad();

    expect(game.currentMap.value, MapNames.town);
    final snapshot = await game.captureTownMap();
    expect(snapshot, isNotNull);
    final map = snapshot!;
    expect(map.mapSize, const Size(1600, 1600));
    expect(map.image.width, 800);
    expect(map.image.height, 800);
    final labels = map.places.map((place) => place.label).toList();
    expect(labels, containsAll(['School', 'Library', 'Clinic', 'Home']));
    for (final place in map.places) {
      expect(place.position.dx, inInclusiveRange(0, 1600));
      expect(place.position.dy, inInclusiveRange(0, 1600));
    }

    final foreground = game.world.children
        .whereType<FadingForegroundMap>()
        .single;
    final player = foreground.focus!;
    expect(
      map.player,
      Offset(
        player.position.x + player.size.x / 2,
        player.position.y + player.size.y / 2,
      ),
    );
  });

  test('town foreground fades while the player stands behind it', () async {
    final game = RoomGame(startAtTown: true);
    await game.onLoad();

    final foreground = game.world.children
        .whereType<FadingForegroundMap>()
        .single;
    final player = foreground.focus!;
    final map = foreground.tileMap.map;
    final tile = foreground.tileMap.destTileSize;
    final covered = List<bool>.filled(map.width * map.height, false);
    for (final layer in map.layers.whereType<TileLayer>()) {
      if (!layer.visible) continue;
      for (var i = 0; i < layer.data!.length; i++) {
        if (layer.data![i] != 0) covered[i] = true;
      }
    }
    final coveredIndex = covered.indexOf(true);

    player.position = Vector2(
      (coveredIndex % map.width) * tile.x,
      (coveredIndex ~/ map.width) * tile.y,
    );
    expect(foreground.isFocusCovered, isTrue);
    foreground.update(1);
    expect(foreground.fade, 1);

    // Out in the open (here: off the map edge) the foreground is solid again.
    player.position = Vector2(-200, -200);
    expect(foreground.isFocusCovered, isFalse);
    foreground.update(1);
    expect(foreground.fade, 0);
  });

  test(
    'foreground is drawn under the player standing in front of it',
    () async {
      final game = RoomGame(startAtTown: true);
      await game.onLoad();

      final foreground = game.world.children
          .whereType<FadingForegroundMap>()
          .single;
      expect(game.world.children, contains(foreground.behindPass));
      final player = foreground.focus!;
      final map = foreground.tileMap.map;
      final tile = foreground.tileMap.destTileSize;
      final filled = List<bool>.filled(map.width * map.height, false);
      for (final layer in map.layers.whereType<TileLayer>()) {
        if (!layer.visible) continue;
        for (var i = 0; i < layer.data!.length; i++) {
          if (layer.data![i] != 0) filled[i] = true;
        }
      }
      // Some foreground tile the player can stand in front of (its solid part
      // ends with it, or nothing solid is under it).
      Rect cellAt(int i) => Rect.fromLTWH(
        (i % map.width) * tile.x,
        (i ~/ map.width) * tile.y,
        tile.x,
        tile.y,
      );
      var found = -1;
      for (var i = 0; i < filled.length && found < 0; i++) {
        if (!filled[i] || i < 2 * map.width) continue;
        player.position = Vector2(cellAt(i).left, cellAt(i).top + 2);
        if (!foreground.isFocusCovered &&
            foreground.cellsBehindFocus.contains(cellAt(i))) {
          found = i;
        }
      }
      expect(found, isNot(-1));
      final column = found % map.width;
      final row = found ~/ map.width;

      // Feet just below it: the player is in front of the tile.
      player.position = Vector2(column * tile.x, row * tile.y + 2);
      expect(foreground.isFocusCovered, isFalse);
      expect(
        foreground.cellsBehindFocus,
        contains(Rect.fromLTWH(column * tile.x, row * tile.y, tile.x, tile.y)),
      );
      foreground.update(1);
      expect(foreground.fade, 0);

      // Behind it (feet above it) the tile covers the player again.
      player.position = Vector2(column * tile.x, (row - 1) * tile.y + 8);
      expect(foreground.isFocusCovered, isTrue);
      expect(foreground.cellsBehindFocus, isNot(contains(cellAt(found))));
    },
  );

  test(
    'school door enters the school map and its exit returns to town',
    () async {
      final game = RoomGame(startAtTown: true, enforceLevelOrder: false);
      game.overlays.addEntry(
        'doorTransition',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();

      final schoolMap = await game.loadMap(MapNames.schoolInterior);
      expect(
        RoomGame.playerSpawnFromMap(
          schoolMap.tileMap.map,
          objectName: MapObjectIds.schoolSpawn,
        ),
        // The one point in the map's PLAYER_SPAWN_POINT layer.
        Vector2(485.333, 605.667),
      );
      final schoolObjects = schoolMap.tileMap.map.layers
          .whereType<ObjectGroup>()
          .expand((layer) => layer.objects)
          .map((object) => object.name);
      expect(
        schoolObjects,
        containsAll([
          MapObjectIds.schoolTeacherCharacter,
          MapObjectIds.schoolTeacherLevel4Character,
          MapObjectIds.schoolPc,
          MapObjectIds.schoolPcLevel4,
        ]),
      );
      game.interact(MapObjectIds.schoolDoor);
      expect(game.overlays.isActive('doorTransition'), isTrue);
      final schoolEntry = mapTriggerRegistry.singleWhere(
        (route) =>
            route.mapName == MapNames.town &&
            route.objectId == MapObjectIds.schoolDoor,
      );
      expect(schoolEntry.targetMap, MapNames.schoolInterior);
      expect(schoolEntry.targetSpawnObjectId, MapObjectIds.schoolSpawn);

      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'school-door-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          lastMapName: MapNames.schoolInterior,
        ),
      );
      final schoolGame = RoomGame(gameState: state);
      schoolGame.overlays.addEntry(
        'doorTransition',
        (context, game) => const SizedBox(),
      );
      await schoolGame.onLoad();

      expect(schoolGame.activeMapName, MapNames.schoolInterior);
      // The spawn is moved up just enough to clear the exit under it;
      // otherwise entering the school would lead straight back to town.
      expect(schoolGame.player.position.x, closeTo(485.333, 0.001));
      expect(schoolGame.player.position.y, closeTo(605.667, 4));
      final exit = schoolGame.world.children
          .whereType<InteractZone>()
          .singleWhere((zone) => zone.action == MapObjectIds.schoolExit);
      expect(exit.toRect().overlaps(schoolGame.player.footBounds), isFalse);
      expect(
        schoolGame.collisionBounds.any(
          (wall) => wall.overlaps(schoolGame.player.footBounds),
        ),
        isFalse,
      );
      expect(
        schoolGame.world.children.whereType<FacingCharacter>(),
        hasLength(1),
      );
      final schoolMapLayers = schoolGame.world.children
          .whereType<TiledComponent>()
          .toList(growable: false);
      expect(schoolMapLayers, hasLength(2));
      final backgroundMap = schoolMapLayers.singleWhere(
        (component) => component.tileMap.map.layers
            .singleWhere((layer) => layer.name == 'floor')
            .visible,
      );
      // Layers above the map's PLAYER layer draw over the player (the wall
      // above each doorway and its sign); the ones below it draw under.
      final foregroundMap = schoolMapLayers.singleWhere(
        (component) => component != backgroundMap,
      );
      expect(schoolGame.player.priority, 1);
      Set<String> visible(TiledComponent component) => {
        for (final layer in component.tileMap.map.layers)
          if (layer.visible) layer.name,
      };
      expect(
        visible(backgroundMap),
        containsAll(['floor', 'wall', 'furniture', 'shadow', 'foreground']),
      );
      expect(visible(foregroundMap), {'up', r'up-\'});
      expect(visible(backgroundMap), isNot(contains('up')));
      schoolGame.onGameResize(Vector2(1366, 650));
      expect(schoolGame.camera.viewfinder.zoom, 2.5);
      final cameraHalfWidth = 1366 / (2 * schoolGame.camera.viewfinder.zoom);
      final cameraHalfHeight = 650 / (2 * schoolGame.camera.viewfinder.zoom);
      final followBehavior = schoolGame.camera.viewfinder.children
          .whereType<FollowBehavior>()
          .single;
      schoolGame.player.position = Vector2.zero();
      followBehavior.update(1 / 60);
      expect(
        schoolGame.camera.viewfinder.position.x - cameraHalfWidth,
        closeTo(0, 0.001),
      );
      expect(
        schoolGame.camera.viewfinder.position.y - cameraHalfHeight,
        closeTo(0, 0.001),
      );
      schoolGame.player.position = Vector2(928, 608);
      followBehavior.update(1 / 60);
      expect(
        schoolGame.camera.viewfinder.position.x + cameraHalfWidth,
        closeTo(960, 0.001),
      );
      expect(
        schoolGame.camera.viewfinder.position.y + cameraHalfHeight,
        closeTo(640, 0.001),
      );
      schoolGame.interact(MapObjectIds.schoolExit);
      expect(schoolGame.overlays.isActive('doorTransition'), isTrue);
      final schoolReturn = mapTriggerRegistry.singleWhere(
        (route) =>
            route.mapName == MapNames.schoolInterior &&
            route.objectId == MapObjectIds.schoolExit,
      );
      expect(schoolReturn.targetMap, MapNames.town);
      expect(schoolReturn.targetDoorId, MapObjectIds.schoolDoor);
      final townMap = await schoolGame.loadMap(MapNames.town);
      expect(
        RoomGame.townDoorSpawnPointsFromMap(
          townMap.tileMap.map,
        )[MapObjectIds.schoolDoor],
        const Offset(1359.67, 1229),
      );
    },
  );

  test(
    'Mr. Cruz introduces L2-T1 before his computer opens the puzzle',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'attendance-header-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          lastMapName: MapNames.schoolInterior,
        ),
      );
      final game = RoomGame(gameState: state, enforceLevelOrder: false);
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('puzzle', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'levelTwoFinalTest',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, isNot(l2T1Puzzle.id));
      expect(game.lockedDoorMessage.value, l2T1TalkToMrCruzFirstMessage);
      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.lockedDoorMessage.value, contains('Use Mr. Cruz'));

      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(game.activeDialogue?.first.speaker, 'Mr. Cruz');
      expect(game.isTaskOverlayActive, isTrue);
      await game.finishMiaDialogue();
      expect(game.levelTwoAttendanceProgress.introSeen, isTrue);
      expect((await state.loadL2T1()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, l2T1Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelTwoAttendanceProgress(
        game.levelTwoAttendanceProgress.copyWith(
          completed: true,
          score: l2T1Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL2T1()).completed, isTrue);
      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, l2T2TalkToMrCruzFirstMessage);
      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(game.activeDialogue?.first.speaker, 'Mr. Cruz');
      await game.finishMiaDialogue();
      expect(game.levelTwoAttendanceTask2Progress.introSeen, isTrue);
      expect((await state.loadL2T2()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, l2T2Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelTwoAttendanceTask2Progress(
        game.levelTwoAttendanceTask2Progress.copyWith(
          completed: true,
          score: l2T2Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL2T2()).completed, isTrue);
      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, l2T3TalkToMrCruzFirstMessage);
      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(
        game.activeDialogue?.any(
          (line) => line.text.contains('Every afternoon the principal asks'),
        ),
        isTrue,
      );
      await game.finishMiaDialogue();
      expect(game.levelTwoAttendanceTask3Progress.introSeen, isTrue);
      expect((await state.loadL2T3()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, l2T3Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelTwoAttendanceTask3Progress(
        game.levelTwoAttendanceTask3Progress.copyWith(
          completed: true,
          score: l2T3Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL2T3()).completed, isTrue);
      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, l2T4TalkToMrCruzFirstMessage);
      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(
        game.activeDialogue?.any(
          (line) => line.text.contains('I pressed X by mistake'),
        ),
        isTrue,
      );
      await game.finishMiaDialogue();
      expect(game.levelTwoAttendanceTask4Progress.introSeen, isTrue);
      expect((await state.loadL2T4()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, l2T4Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelTwoAttendanceTask4Progress(
        game.levelTwoAttendanceTask4Progress.copyWith(
          completed: true,
          score: l2T4Puzzle.reward,
          attempts: 1,
          wrongClicks: 2,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL2T4()).completed, isTrue);
      expect((await state.loadL2T4()).wrongClicks, 2);
      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, l2T5TalkToMrCruzFirstMessage);
      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(
        game.activeDialogue?.any(
          (line) => line.text.contains('I only know how to press numbers'),
        ),
        isTrue,
      );
      await game.finishMiaDialogue();
      expect(game.levelTwoAttendanceTask5Progress.introSeen, isTrue);
      expect((await state.loadL2T5()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.activePuzzleId, l2T5Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelTwoAttendanceTask5Progress(
        game.levelTwoAttendanceTask5Progress.copyWith(
          completed: true,
          score: l2T5Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect((await state.loadL2T5()).completed, isTrue);
      expect(game.objectiveHint.value, l2T5TaskCompleteHint);
      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, l2T5TaskAlreadyCompletedMessage);

      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(game.activeDialogue, l2T5FinalTestDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('levelTwoFinalTest'), isTrue);
      game.leaveLevelTwoFinalTest();
      expect(game.overlays.isActive('levelTwoFinalTest'), isFalse);

      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(game.activeDialogue, l2T5FinalTestDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('levelTwoFinalTest'), isTrue);
      await game.completeLevelTwoFinalTest();
      expect((await state.loadL2T5()).testCompleted, isTrue);
      expect(game.activeDialogue, l2T5FinaleDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('miaDialogue'), isFalse);
      game.interact(MapObjectIds.schoolTeacherCharacter);
      expect(game.activeDialogue, isNull);
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.activeDialogue?.first.speaker, 'Ms. Santos');
      expect(game.activeDialogue, l4T1IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourGradesTask1Progress.introSeen, isTrue);
      expect((await state.loadL4T1()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPc);
      expect(game.lockedDoorMessage.value, contains('Use Ms. Santos'));
      expect(game.isPuzzleOverlayActive, isFalse);
      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.activePuzzleId, l4T1Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelFourGradesTask1Progress(
        game.levelFourGradesTask1Progress.copyWith(
          completed: true,
          score: l4T1Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.activeDialogue, l4T2IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourGradesTask2Progress.introSeen, isTrue);
      expect((await state.loadL4T2()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.activePuzzleId, l4T2Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelFourGradesTask2Progress(
        game.levelFourGradesTask2Progress.copyWith(
          completed: true,
          score: l4T2Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.activeDialogue, l4T3IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourGradesTask3Progress.introSeen, isTrue);
      expect((await state.loadL4T3()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.activePuzzleId, l4T3Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelFourGradesTask3Progress(
        game.levelFourGradesTask3Progress.copyWith(
          completed: true,
          score: l4T3Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.activeDialogue, l4T4IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourGradesTask4Progress.introSeen, isTrue);
      expect((await state.loadL4T4()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.activePuzzleId, l4T4Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelFourGradesTask4Progress(
        game.levelFourGradesTask4Progress.copyWith(
          completed: true,
          score: l4T4Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.activeDialogue, l4T5IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourGradesTask5Progress.introSeen, isTrue);
      expect((await state.loadL4T5()).introSeen, isTrue);

      game.interact(MapObjectIds.schoolPcLevel4);
      expect(game.activePuzzleId, l4T5Puzzle.id);
      expect(game.isPuzzleOverlayActive, isTrue);
      await game.saveLevelFourGradesTask5Progress(
        game.levelFourGradesTask5Progress.copyWith(
          completed: true,
          score: l4T5Puzzle.reward,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.objectiveHint.value, l4FinalTestHint);

      final returningGame = RoomGame(
        gameState: state,
        enforceLevelOrder: false,
      );
      returningGame.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      returningGame.overlays.addEntry(
        'levelFourFinalTest',
        (context, game) => const SizedBox(),
      );
      await returningGame.onLoad();
      expect(returningGame.objectiveHint.value, l4FinalTestHint);
      returningGame.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(returningGame.activeDialogue, l4FinalTestIntroDialogue);
      await returningGame.finishMiaDialogue();
      expect(returningGame.overlays.isActive('levelFourFinalTest'), isTrue);
      returningGame.leaveLevelFourFinalTest();
      expect(returningGame.overlays.isActive('levelFourFinalTest'), isFalse);

      returningGame.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(returningGame.activeDialogue, l4FinalTestIntroDialogue);
      await returningGame.finishMiaDialogue();
      await returningGame.completeLevelFourFinalTest();
      expect((await state.loadL4T5()).testCompleted, isTrue);
      expect(returningGame.activeDialogue, l4FinaleDialogue);
      await returningGame.finishMiaDialogue();
      expect(returningGame.activeDialogue, isNull);
      expect(returningGame.objectiveHint.value, l4LevelCompleteHint);
      returningGame.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(returningGame.lockedDoorMessage.value, l4LevelCompleteHint);
    },
  );

  test(
    'the default screen starts in room.tmx with its spawn and PC triggers',
    () async {
      expect(const RoomScreen().startAtTown, isFalse);

      final game = RoomGame();
      final tiled = await game.loadMap('room');
      final map = tiled.tileMap.map;
      final spawn = RoomGame.playerSpawnFromMap(
        map,
        objectName: 'spawn_point',
        mapName: 'room.tmx',
      );
      final interactions = game
          .interactZonesFromMap(map, mapName: 'room')
          .map((zone) => zone.action)
          .toSet();

      expect(spawn.x, closeTo(77.4491, 0.0001));
      expect(spawn.y, closeTo(146.293, 0.0001));
      expect(
        interactions,
        containsAll([MapObjectIds.tutorialExit, MapObjectIds.tutorialPc]),
      );
      expect(
        map.layers.whereType<ObjectGroup>().every((layer) => !layer.visible),
        isTrue,
      );
    },
  );

  test(
    'spawn validation includes the map filename and chosen object name',
    () async {
      final game = RoomGame();
      final tiled = await game.loadMap('town');
      final map = tiled.tileMap.map;

      expect(
        () => RoomGame.playerSpawnFromMap(
          map,
          objectName: 'missing_spawn',
          mapName: 'broken_room.tmx',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('broken_room.tmx'),
              contains('missing_spawn'),
              contains('found 0'),
            ),
          ),
        ),
      );
    },
  );

  test(
    'L1-T1 loads the renamed room and its spawn, Mia and interaction triggers',
    () async {
      final game = RoomGame();
      final tiled = await game.loadMap(MapNames.miaRoom);
      final map = tiled.tileMap.map;
      final zones = game.interactZonesFromMap(map, mapName: MapNames.miaRoom);
      final interactions = zones.map((zone) => zone.action).toSet();
      final spawn = RoomGame.playerSpawnFromMap(
        map,
        objectName: MapObjectIds.miaRoomSpawn,
        mapName: '${MapNames.miaRoom}.tmx',
      );
      final exit = map.layers
          .whereType<ObjectGroup>()
          .expand((layer) => layer.objects)
          .singleWhere((object) => object.name == MapObjectIds.miaExit);
      final footBounds = Rect.fromLTWH(
        spawn.x + playerFootHitboxX,
        spawn.y + playerFootHitboxY,
        playerFootHitboxWidth,
        playerFootHitboxHeight,
      );
      final exitBounds = Rect.fromLTWH(exit.x, exit.y, exit.width, exit.height);
      final miaPosition = RoomGame.miaPositionFromMap(map);
      final miaBounds = RoomGame.miaCollisionBoundsFromMap(map);
      final miaTalkZone = zones.singleWhere(
        (zone) => zone.action == MapObjectIds.miaNpc,
      );
      final adjacentPlayerFeet = Rect.fromLTWH(
        miaPosition.x - 32 + playerFootHitboxX,
        miaPosition.y + playerFootHitboxY,
        playerFootHitboxWidth,
        playerFootHitboxHeight,
      );
      final miaTalkBounds = Rect.fromLTWH(
        miaTalkZone.position.x,
        miaTalkZone.position.y,
        miaTalkZone.size.x,
        miaTalkZone.size.y,
      );

      expect(spawn, Vector2(160.714, 260));
      expect(footBounds.overlaps(exitBounds), isFalse);
      expect(miaPosition.x, closeTo(189.568, 0.001));
      expect(miaPosition.y, closeTo(137.03, 0.001));
      expect(
        miaTalkBounds.overlaps(adjacentPlayerFeet),
        isTrue,
        reason:
            '$miaTalkBounds should contain adjacent player feet '
            '$adjacentPlayerFeet',
      );
      expect(RoomGame.collisionBoundsFromMap(map), hasLength(10));
      expect(map.tilesets.map((tileset) => tileset.source), [
        'tilesets/base_chip.tsx',
        null,
        'tilesets/task_room_office.tsx',
        'tilesets/base_chip.tsx',
        'tilesets/Female 02-1.tsx',
      ]);
      expect(map.tilesets.map((tileset) => tileset.tileWidth), [
        32,
        32,
        32,
        32,
        32,
      ]);
      expect(map.tilesets.map((tileset) => tileset.tileHeight), [
        32,
        32,
        32,
        32,
        32,
      ]);
      expect(map.tilesets.map((tileset) => tileset.image?.source), [
        'base_chip_extruded.png',
        'tilesets/female_06-2.png',
        'office_carpet_extruded.png',
        'base_chip_extruded.png',
        'Female 02-1.png',
      ]);
      expect(RoomGame.collisionBoundsFromMap(map), contains(miaBounds));
      expect(miaBounds.left, closeTo(189.568, 0.001));
      expect(miaBounds.top, closeTo(137.03, 0.001));
      expect(miaBounds.width, closeTo(32, 0.001));
      expect(miaBounds.height, closeTo(32, 0.001));
      expect(
        interactions,
        containsAll([
          MapObjectIds.miaExit,
          MapObjectIds.miaPc,
          MapObjectIds.miaNpc,
        ]),
      );
      final legacyNameMap = await game.loadMap(MapNames.legacyMiaRoom);
      expect(legacyNameMap.tileMap.map.width, 10);
      expect(
        map.layers.whereType<ObjectGroup>().every((layer) => !layer.visible),
        isTrue,
      );
    },
  );

  test('town camera uses integer zoom and pixel-aligned follow', () async {
    final game = RoomGame(startAtTown: true);
    await game.onLoad();
    game.onGameResize(Vector2(1366, 650));

    final zoom = game.camera.viewfinder.zoom;
    final originX = 1366 / 2 - game.camera.viewfinder.position.x * zoom;
    final originY = 650 / 2 - game.camera.viewfinder.position.y * zoom;
    final followBehavior = game.camera.viewfinder.children
        .whereType<FollowBehavior>()
        .single;
    final halfViewport = Vector2(1366, 650) / (2 * zoom);

    expect(zoom, 2.5);
    expect(game.camera.viewfinder.considerViewport, isFalse);
    expect(originX, closeTo(originX.roundToDouble(), 0.0001));
    expect(originY, closeTo(originY.roundToDouble(), 0.0001));

    game.player.position = Vector2.zero();
    followBehavior.update(1 / 60);
    expect(game.camera.viewfinder.position - halfViewport, Vector2.zero());

    game.player.position = Vector2(1600, 1600);
    followBehavior.update(1 / 60);
    expect(game.camera.viewfinder.position + halfViewport, Vector2.all(1600));
  });

  test(
    'town stubs show a locked message without starting a transition',
    () async {
      final game = RoomGame(startAtTown: true);
      await game.onLoad();

      for (final door in [MapObjectIds.door2, MapObjectIds.playerDoor]) {
        game.interact(door);

        expect(game.lockedDoorMessage.value, 'This door is locked for now.');
        expect(game.inputLocked.value, isFalse);
        expect(game.overlays.isActive('doorTransition'), isFalse);
      }
    },
  );

  test(
    'taking the tutorial shows its objective and keeps the exit gated',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'tutorial-take-test', store: store);
      final game = RoomGame(gameState: state);
      game.overlays.addEntry('intro', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'tutorialChoice',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('computer', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'exitBlocked',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();

      game.inputLocked.value = true;
      await game.finishInitialDialogue();
      await game.handleTutorialChoice(
        intro_data.IntroDialogueChoiceAction.takeTutorial,
      );

      final progress = await state.loadGameFlowProgress();
      expect(progress.introDialogueSeen, isTrue);
      expect(progress.tutorialChoiceMade, isTrue);
      expect(progress.tutorialSkipped, isFalse);
      expect(progress.tutorialCompleted, isFalse);
      expect(game.objectiveHint.value, intro_data.tutorialGoToComputerHint);
      expect(game.tutorialPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.tutorialExit);
      expect(
        game.lockedDoorMessage.value,
        intro_data.tutorialExitBlockedMessage,
      );
      expect(game.overlays.isActive('mapTransition'), isFalse);

      game.interact(MapObjectIds.tutorialPc);
      expect(game.overlays.isActive('computer'), isTrue);
    },
  );

  test('intro and pending choice resume once across reloads', () async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    final state = GameState(
      userId: 'tutorial-choice-reload-test',
      store: store,
    );

    RoomGame createGame() {
      final game = RoomGame(gameState: state);
      game.overlays.addEntry('intro', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'tutorialChoice',
        (context, game) => const SizedBox(),
      );
      return game;
    }

    final newGame = createGame();
    await newGame.onLoad();
    newGame.update(0);
    newGame.showInitialPrompt();
    expect(newGame.overlays.isActive('intro'), isTrue);
    expect(newGame.overlays.isActive('tutorialChoice'), isFalse);

    await newGame.finishInitialDialogue();
    expect(newGame.overlays.isActive('tutorialChoice'), isTrue);
    final pendingChoiceProgress = await state.loadGameFlowProgress();
    expect(pendingChoiceProgress.introDialogueSeen, isTrue);
    expect(pendingChoiceProgress.tutorialChoiceMade, isFalse);

    final reloadedChoice = createGame();
    await reloadedChoice.onLoad();
    reloadedChoice.update(0);
    reloadedChoice.showInitialPrompt();
    expect(reloadedChoice.overlays.isActive('intro'), isFalse);
    expect(reloadedChoice.overlays.isActive('tutorialChoice'), isTrue);
    await reloadedChoice.handleTutorialChoice(
      intro_data.IntroDialogueChoiceAction.takeTutorial,
    );
    expect(reloadedChoice.controlsLocked, isFalse);

    final returningGame = createGame();
    await returningGame.onLoad();
    returningGame.update(0);
    returningGame.showInitialPrompt();
    expect(returningGame.overlays.isActive('intro'), isFalse);
    expect(returningGame.overlays.isActive('tutorialChoice'), isFalse);
  });

  test('tutorial skip buttons open the existing confirmation dialog', () async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    final state = GameState(
      userId: 'tutorial-computer-skip-test',
      store: store,
    );
    final game = RoomGame(gameState: state);
    game.overlays.addEntry('computer', (context, game) => const SizedBox());
    game.overlays.addEntry('trail', (context, game) => const SizedBox());
    game.overlays.addEntry(
      'tutorialChoice',
      (context, game) => const SizedBox(),
    );
    await game.onLoad();

    game.showOverlay('computer');
    game.openTutorialSkipConfirmation();

    expect(game.overlays.isActive('computer'), isFalse);
    expect(game.overlays.isActive('tutorialChoice'), isTrue);
    expect(
      game.activeTutorialChoice.value,
      intro_data.tutorialSkipConfirmationStep,
    );
    await game.handleTutorialChoice(
      intro_data.IntroDialogueChoiceAction.goBack,
    );
    expect(game.activeTutorialChoice.value, intro_data.tutorialChoiceStep);
  });

  test(
    'skipping is confirmed, persisted, and leaves tutorial PC usable',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'tutorial-skip-test', store: store);
      final transition = const MapTransitionConfig(
        videoPath: 'assets/videos/town_bus_night_drive_sound.mp4',
        nextMapName: MapNames.town,
        spawnObjectName: MapObjectIds.townSpawn,
      );
      final game = RoomGame(gameState: state, exitTransition: transition);
      game.overlays.addEntry('intro', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'tutorialChoice',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('computer', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'mapTransition',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();

      game.inputLocked.value = true;
      await game.finishInitialDialogue();
      await game.handleTutorialChoice(
        intro_data.IntroDialogueChoiceAction.requestSkip,
      );
      expect(
        game.activeTutorialChoice.value,
        intro_data.tutorialSkipConfirmationStep,
      );
      await game.handleTutorialChoice(
        intro_data.IntroDialogueChoiceAction.goBack,
      );
      expect(game.activeTutorialChoice.value, intro_data.tutorialChoiceStep);
      await game.handleTutorialChoice(
        intro_data.IntroDialogueChoiceAction.requestSkip,
      );
      await game.handleTutorialChoice(
        intro_data.IntroDialogueChoiceAction.confirmSkip,
      );

      final progress = await state.loadGameFlowProgress();
      expect(progress.introDialogueSeen, isTrue);
      expect(progress.tutorialChoiceMade, isTrue);
      expect(progress.tutorialSkipped, isTrue);
      expect(progress.tutorialCompleted, isTrue);
      expect(game.objectiveHint.value, intro_data.tutorialHeadOutHint);
      expect(game.tutorialPcMarkerVisible.value, isFalse);
      expect(game.completedLessons.value, isEmpty);
      expect(game.lessonTestScores.value, isEmpty);

      game.interact(MapObjectIds.tutorialPc);
      expect(game.overlays.isActive('computer'), isTrue);
      game.hideOverlay('computer');
      game.interact(MapObjectIds.tutorialExit);
      expect(game.activeTransition?.videoPath, transition.videoPath);
      expect(game.activeTransition?.marksBusVideoSeen, isTrue);
    },
  );

  test('room exit and town doors start the existing fade transition', () async {
    final homeGame = RoomGame(
      exitTransition: const MapTransitionConfig(
        videoPath: 'assets/videos/town_bus_night_drive_sound.mp4',
        nextMapName: MapNames.town,
        spawnObjectName: MapObjectIds.townSpawn,
        marksBusVideoSeen: true,
      ),
    );
    homeGame.overlays.addEntry(
      'mapTransition',
      (context, game) => const SizedBox(),
    );
    await homeGame.onLoad();
    homeGame.completedLessons.value = Set<int>.from(
      allLessons.map((lesson) => lesson.number),
    );

    homeGame.interact(MapObjectIds.tutorialExit);
    expect(homeGame.inputLocked.value, isTrue);
    expect(homeGame.overlays.isActive('mapTransition'), isTrue);

    final townGame = RoomGame(startAtTown: true);
    townGame.overlays.addEntry(
      'doorTransition',
      (context, game) => const SizedBox(),
    );
    await townGame.onLoad();
    townGame.interact('door_1');

    expect(townGame.inputLocked.value, isTrue);
    expect(townGame.overlays.isActive('doorTransition'), isTrue);
  });

  test('PC actions are exact and scoped to their current map', () async {
    final tutorialGame = RoomGame();
    tutorialGame.overlays.addEntry(
      'computer',
      (context, game) => const SizedBox(),
    );
    tutorialGame.overlays.addEntry(
      'puzzle',
      (context, game) => const SizedBox(),
    );
    await tutorialGame.onLoad();
    tutorialGame.interact(MapObjectIds.miaPc);
    expect(tutorialGame.overlays.isActive('puzzle'), isFalse);
    tutorialGame.interact(MapObjectIds.tutorialPc);
    expect(tutorialGame.overlays.isActive('computer'), isTrue);

    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    addTearDown(store.close);
    final state = GameState(userId: 'mia-room-test', store: store);
    await state.saveGameFlowProgress(
      const GameFlowProgress(
        tutorialCompleted: true,
        busVideoSeen: true,
        lastMapName: MapNames.miaRoom,
      ),
    );
    final requestedPuzzles = <String>[];
    final requestedDialogue = <String>[];
    final miaGame = RoomGame(
      gameState: state,
      onPuzzleRequested: requestedPuzzles.add,
      onDialogueRequested: requestedDialogue.add,
    );
    miaGame.overlays.addEntry('puzzle', (context, game) => const SizedBox());
    miaGame.overlays.addEntry(
      'miaDialogue',
      (context, game) => const SizedBox(),
    );
    await miaGame.onLoad();
    expect(miaGame.activeMapName, MapNames.miaRoom);

    miaGame.interact(MapObjectIds.miaNpc);
    expect(requestedDialogue, ['mia']);
    expect(miaGame.overlays.isActive('miaDialogue'), isTrue);
    await miaGame.finishMiaDialogue();
    miaGame.closePuzzle();
    miaGame.interact(MapObjectIds.miaPc);
    expect(requestedPuzzles, ['l1-t1']);
    expect(miaGame.overlays.isActive('puzzle'), isTrue);
  });

  test(
    'Mia room entry stays playable and dialogue does not launch the puzzle',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'mia-room-flow-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          busVideoSeen: true,
          lastMapName: MapNames.miaRoom,
        ),
      );
      final game = RoomGame(gameState: state);
      game.overlays.addEntry(
        'doorTransition',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry('puzzle', (context, game) => const SizedBox());
      await game.onLoad();

      game.onGameResize(Vector2.all(640));
      expect(game.camera.viewfinder.position, Vector2.all(160));
      expect(game.camera.viewfinder.zoom, lessThan(2));
      final playerBottomScreen =
          320 +
          (game.player.position.y + game.player.size.y - 160) *
              game.camera.viewfinder.zoom;
      expect(playerBottomScreen, lessThan(640 - 16));

      game.startDoorTransition(
        MapNames.miaRoom,
        spawnObjectName: MapObjectIds.spawnPoint,
      );
      game.finishDoorTransition();

      expect(game.activeMapName, MapNames.miaRoom);
      expect(game.overlays.isActive('miaDialogue'), isFalse);
      expect(game.overlays.isActive('puzzle'), isFalse);
      expect(game.controlsLocked, isFalse);
      game.setMovementDirection(Vector2(1, 0));
      expect(game.movementDirection.x, 1);
      game.setMovementDirection(Vector2.zero());

      game.interact(MapObjectIds.miaPc);
      expect(game.lockedDoorMessage.value, l1T1TalkToMiaFirstMessage);
      expect(game.overlays.isActive('puzzle'), isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, hasLength(11));
      expect(game.overlays.isActive('miaDialogue'), isTrue);
      await game.finishMiaDialogue();
      expect(game.levelOneProgress.introSeen, isTrue);
      expect(game.overlays.isActive('puzzle'), isFalse);
      expect(game.controlsLocked, isFalse);
      expect(game.objectiveHint.value, l1T1GoToComputerHint);
      expect(game.taskPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.miaPc);
      expect(game.overlays.isActive('puzzle'), isTrue);
      game.closePuzzle();
      expect(game.controlsLocked, isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.controlsLocked, isTrue);
      game.closeTaskOverlayForInterruption();
      expect(game.overlays.isActive('miaDialogue'), isFalse);
      expect(game.controlsLocked, isFalse);

      final returningGame = RoomGame(gameState: state);
      returningGame.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      returningGame.overlays.addEntry(
        'puzzle',
        (context, game) => const SizedBox(),
      );
      await returningGame.onLoad();
      expect(returningGame.levelOneProgress.introSeen, isTrue);
      expect(returningGame.overlays.isActive('miaDialogue'), isFalse);
      expect(returningGame.overlays.isActive('puzzle'), isFalse);
      expect(returningGame.objectiveHint.value, l1T1GoToComputerHint);
    },
  );

  test(
    'completing each Mia task unlocks the next dialogue and PC puzzle',
    () async {
      final store = OfflineGameProgressStore(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      addTearDown(store.close);
      final state = GameState(userId: 'completed-mia-test', store: store);
      await state.saveGameFlowProgress(
        const GameFlowProgress(
          tutorialCompleted: true,
          busVideoSeen: true,
          lastMapName: MapNames.miaRoom,
        ),
      );
      final game = RoomGame(gameState: state);
      game.overlays.addEntry('puzzle', (context, game) => const SizedBox());
      game.overlays.addEntry(
        'miaDialogue',
        (context, game) => const SizedBox(),
      );
      game.overlays.addEntry(
        'levelOneFinalTest',
        (context, game) => const SizedBox(),
      );
      await game.onLoad();
      await game.saveLevelOneProgress(
        const L1T1Progress(completed: true, introSeen: true, score: 100),
      );
      game.closePuzzle();

      expect(game.objectiveHint.value, l1T2TalkToMiaHint);
      expect(game.taskPcMarkerVisible.value, isFalse);
      game.interact(MapObjectIds.miaPc);
      expect(game.lockedDoorMessage.value, l1T2TalkToMiaFirstMessage);
      expect(game.overlays.isActive('puzzle'), isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, l1T2IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelTwoProgress.introSeen, isTrue);
      expect(game.objectiveHint.value, l1T2GoToComputerHint);
      expect(game.taskPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.miaPc);
      expect(game.activePuzzleId, 'L1-T2');
      expect(game.overlays.isActive('puzzle'), isTrue);
      await game.saveLevelTwoProgress(
        const L1T2Progress(
          completed: true,
          introSeen: true,
          score: 1000,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect(game.objectiveHint.value, l1T3TalkToMiaHint);
      expect(game.taskPcMarkerVisible.value, isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, l1T3IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelThreeProgress.introSeen, isTrue);
      expect(game.objectiveHint.value, l1T3GoToComputerHint);
      expect(game.taskPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.miaPc);
      expect(game.activePuzzleId, 'L1-T3');
      expect(game.overlays.isActive('puzzle'), isTrue);
      await game.saveLevelThreeProgress(
        const L1T3Progress(
          completed: true,
          introSeen: true,
          score: 1000,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect(game.objectiveHint.value, l1T4TalkToMiaHint);
      expect(game.taskPcMarkerVisible.value, isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, l1T4IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFourProgress.introSeen, isTrue);
      expect(game.objectiveHint.value, l1T4GoToComputerHint);
      expect(game.taskPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.miaPc);
      expect(game.activePuzzleId, 'L1-T4');
      expect(game.overlays.isActive('puzzle'), isTrue);
      await game.saveLevelFourProgress(
        const L1T4Progress(
          completed: true,
          introSeen: true,
          score: 998,
          attempts: 1,
          wrongClicks: 2,
        ),
      );
      game.closePuzzle();
      expect(game.objectiveHint.value, l1T5TalkToMiaHint);
      expect(game.taskPcMarkerVisible.value, isFalse);

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, l1T5IntroDialogue);
      await game.finishMiaDialogue();
      expect(game.levelFiveProgress.introSeen, isTrue);
      expect(game.objectiveHint.value, l1T5GoToComputerHint);
      expect(game.taskPcMarkerVisible.value, isTrue);

      game.interact(MapObjectIds.miaPc);
      expect(game.activePuzzleId, 'L1-T5');
      expect(game.overlays.isActive('puzzle'), isTrue);
      await game.saveLevelFiveProgress(
        const L1T5Progress(
          completed: true,
          introSeen: true,
          score: 1000,
          attempts: 1,
        ),
      );
      game.closePuzzle();
      expect(game.objectiveHint.value, l1T5TaskCompleteHint);
      expect(game.taskPcMarkerVisible.value, isFalse);
      game.setMovementDirection(Vector2(1, 0));
      expect(game.movementDirection.x, 1);
      game.setMovementDirection(Vector2.zero());

      game.interact(MapObjectIds.miaNpc);
      expect(game.activeDialogue, l1T5FinalTestDialogue);
      await game.finishMiaDialogue();
      expect(game.overlays.isActive('levelOneFinalTest'), isTrue);
      expect((await state.loadL1T1()).completed, isTrue);
      expect((await state.loadL1T2()).completed, isTrue);
      expect((await state.loadL1T3()).completed, isTrue);
      expect((await state.loadL1T4()).wrongClicks, 2);
      expect((await state.loadL1T5()).completed, isTrue);
    },
  );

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

  test('movement and interactions are blocked while an overlay is open', () {
    final game = RoomGame();
    game.overlays.addEntry('computer', (context, game) => const SizedBox());
    game.overlays.addEntry('intro', (context, game) => const SizedBox());

    game.inputLocked.value = true;
    game.setMovementDirection(Vector2(1, 0));
    expect(game.movementDirection.length, 0);
    game.interact(MapObjectIds.tutorialPc);
    expect(game.overlays.isActive('computer'), isFalse);

    game.inputLocked.value = false;
    game.showOverlay('intro');
    game.setMovementDirection(Vector2(1, 0));
    expect(game.movementDirection.length, 0);

    game.hideOverlay('intro');
    game.setMovementDirection(Vector2(1, 0));
    expect(game.movementDirection.x, 1);
  });

  test('an incomplete tutorial blocks its exit with an overlay', () async {
    final game = RoomGame();
    game.overlays.addEntry('exitBlocked', (context, game) => const SizedBox());
    await game.onLoad();

    game.interact(MapObjectIds.tutorialExit);

    expect(game.canExit, isFalse);
    expect(game.overlays.isActive('exitBlocked'), isTrue);
    expect(game.uiOpen.value, isTrue);
    game.interact(MapObjectIds.tutorialExit);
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
