import 'dart:io';

import 'package:codenect_project/data/building_levels_data.dart';
import 'package:codenect_project/data/map_object_ids.dart';
import 'package:codenect_project/data/story_progress.dart';
import 'package:codenect_project/models/game_flow_progress.dart';
import 'package:codenect_project/models/l1_t5_progress.dart';
import 'package:codenect_project/models/l2_t5_progress.dart';
import 'package:codenect_project/models/l3_t6_progress.dart';
import 'package:codenect_project/models/l4_t5_progress.dart';
import 'package:codenect_project/models/level_task_progress.dart';
import 'package:codenect_project/models/task_guide_entry.dart';
import 'package:codenect_project/room_game.dart';
import 'package:codenect_project/services/game_state.dart';
import 'package:codenect_project/services/offline_game_progress_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _dir = Directory.systemTemp.createTempSync('codenect_order');
var _count = 0;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);
  tearDownAll(() => _dir.deleteSync(recursive: true));

  Future<(RoomGame, GameState)> gameIn(
    String mapName, {
    Future<void> Function(GameState state)? progress,
  }) async {
    final store = OfflineGameProgressStore(
      databaseFactory: databaseFactoryFfi,
      databasePath: p.join(_dir.path, 'order${_count++}.db'),
    );
    addTearDown(store.close);
    final state = GameState(userId: 'order-test', store: store);
    await state.saveGameFlowProgress(
      GameFlowProgress(tutorialCompleted: true, lastMapName: mapName),
    );
    await progress?.call(state);
    final game = RoomGame(gameState: state);
    for (final name in ['doorTransition', 'miaDialogue', 'puzzle']) {
      game.overlays.addEntry(name, (context, game) => const SizedBox());
    }
    await game.onLoad();
    return (game, state);
  }

  test('a new player starts with Level 1: only Mia\'s house is open', () async {
    final (game, _) = await gameIn(MapNames.town);
    expect(game.storyLevelNumber, 1);

    // The quest journal says where to go, and lists all ten levels.
    expect(game.objectiveHint.value, storyLevel(1).goHint);
    final journal = game.taskGuideEntries.value;
    expect(journal, hasLength(10));
    expect(journal.first.title, "Level 1 · Mia's House");
    expect(journal.first.status, TaskGuideStatus.active);
    expect(
      journal.skip(1).every((e) => e.status == TaskGuideStatus.locked),
      isTrue,
    );

    for (final door in [
      MapObjectIds.schoolDoor,
      MapObjectIds.clinicDoor,
      MapObjectIds.libraryDoor,
      MapObjectIds.waterStationDoor,
      MapObjectIds.door3,
      MapObjectIds.airportRoad,
      MapObjectIds.busStationDoor,
    ]) {
      game.interact(door);
      expect(game.overlays.isActive('doorTransition'), isFalse, reason: door);
      expect(
        game.lockedDoorMessage.value,
        allOf(contains('opens at Level'), contains("talk to Mia")),
        reason: door,
      );
    }

    game.interact(MapObjectIds.door1);
    expect(game.overlays.isActive('doorTransition'), isTrue);
  });

  test('finishing Level 1 opens the school, and only the school', () async {
    final (game, _) = await gameIn(
      MapNames.town,
      progress: (state) =>
          state.saveL1T5(const L1T5Progress(completed: true, introSeen: true)),
    );
    expect(game.storyLevelNumber, 2);
    expect(game.objectiveHint.value, contains('Mr. Cruz'));
    expect(game.taskGuideEntries.value.first.status, TaskGuideStatus.complete);
    expect(game.taskGuideEntries.value[1].status, TaskGuideStatus.active);

    game.interact(MapObjectIds.libraryDoor);
    expect(
      game.lockedDoorMessage.value,
      startsWith('Library opens at Level 5. Finish Level 2 first'),
    );
    expect(game.overlays.isActive('doorTransition'), isFalse);

    game.interact(MapObjectIds.schoolDoor);
    expect(game.overlays.isActive('doorTransition'), isTrue);
  });

  test(
    'Ms. Santos (Level 4) waits until the clinic (Level 3) is done',
    () async {
      final (game, _) = await gameIn(
        MapNames.schoolInterior,
        progress: (state) async {
          await state.saveL1T5(const L1T5Progress(completed: true));
          await state.saveL2T5(
            const L2T5Progress(
              completed: true,
              introSeen: true,
              testCompleted: true,
            ),
          );
        },
      );
      expect(game.storyLevelNumber, 3);
      expect(game.objectiveHint.value, contains('Dr. Reyes'));

      game.nearZone.value = MapObjectIds.schoolTeacherLevel4Character;
      game.interact(MapObjectIds.schoolTeacherLevel4Character);
      expect(game.overlays.isActive('miaDialogue'), isFalse);
      expect(game.lockedDoorMessage.value, contains('clinic'));

      game.nearZone.value = MapObjectIds.schoolPc;
      game.interact(MapObjectIds.schoolPc);
      expect(game.overlays.isActive('puzzle'), isFalse);
      expect(game.lockedDoorMessage.value, contains('clinic'));
    },
  );

  /// Saves Levels 1 to [last] as finished.
  Future<void> finishLevelsUpTo(GameState state, int last) async {
    await state.saveL1T5(const L1T5Progress(completed: true, introSeen: true));
    await state.saveL2T5(
      const L2T5Progress(completed: true, introSeen: true, testCompleted: true),
    );
    await state.saveL3T6(
      const L3T6Progress(completed: true, introSeen: true, testCompleted: true),
    );
    await state.saveL4T5(
      const L4T5Progress(completed: true, introSeen: true, testCompleted: true),
    );
    for (final level in buildingLevels.where((l) => l.number <= last)) {
      for (final task in level.tasks) {
        await state.saveBuildingTask(
          task.puzzle.id,
          LevelTaskProgress(
            completed: true,
            introSeen: true,
            testCompleted: task == level.tasks.last,
          ),
        );
      }
    }
  }

  test('finishing Level 8 opens the bus station for Level 9', () async {
    final (game, _) = await gameIn(
      MapNames.town,
      progress: (state) => finishLevelsUpTo(state, 8),
    );
    expect(game.storyLevelNumber, 9);
    expect(game.objectiveHint.value, contains('Mang Rodel'));
    expect(game.taskGuideEntries.value[8].status, TaskGuideStatus.active);

    game.interact(MapObjectIds.busStationDoor);
    expect(game.overlays.isActive('doorTransition'), isTrue);
  });

  test('the airport terminal waits for Level 10', () async {
    final (atLevel9, _) = await gameIn(
      MapNames.airport,
      progress: (state) => finishLevelsUpTo(state, 8),
    );
    atLevel9.interact(MapObjectIds.airportTerminalDoor);
    expect(atLevel9.overlays.isActive('doorTransition'), isFalse);
    expect(
      atLevel9.lockedDoorMessage.value,
      startsWith('Airport opens at Level 10. Finish Level 9 first'),
    );

    final (atLevel10, _) = await gameIn(
      MapNames.airport,
      progress: (state) => finishLevelsUpTo(state, 9),
    );
    expect(atLevel10.storyLevelNumber, 10);
    atLevel10.interact(MapObjectIds.airportTerminalDoor);
    expect(atLevel10.overlays.isActive('doorTransition'), isTrue);
  });

  test('every level is in the game and counts when finished', () async {
    expect(storyLevels.every((level) => level.available), isTrue);
    expect(buildingLevels.map((level) => level.number), [5, 6, 7, 8, 9, 10]);
    final (game, _) = await gameIn(
      MapNames.town,
      progress: (state) => finishLevelsUpTo(state, 10),
    );
    for (var level = 1; level <= 10; level++) {
      expect(game.isLevelDone(level), isTrue, reason: 'Level $level');
    }
    expect(
      game.taskGuideEntries.value.every(
        (entry) => entry.status == TaskGuideStatus.complete,
      ),
      isTrue,
    );
  });

  test('locked messages point to the current level', () {
    expect(
      lockedStoryDoorMessage(doorLevel: 7, current: 3),
      'Sari-Sari Store opens at Level 7. Finish Level 3 first: '
      '${storyLevel(3).goHint}',
    );
  });
}
