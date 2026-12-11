import 'map_object_ids.dart';
import 'l1_t1_dialogue.dart' show DialogueLine;
import 'l1_t1_puzzle_data.dart' show PuzzleData;
import 'l5_final_test_dialogue.dart' as l5Final;
import 'l5_t1_dialogue.dart' as l5t1Dialogue;
import 'l5_t1_puzzle_data.dart' show l5T1Puzzle;
import 'l5_t2_dialogue.dart' as l5t2Dialogue;
import 'l5_t2_puzzle_data.dart' show l5T2Puzzle;
import 'l5_t3_dialogue.dart' as l5t3Dialogue;
import 'l5_t3_puzzle_data.dart' show l5T3Puzzle;
import 'l5_t4_dialogue.dart' as l5t4Dialogue;
import 'l5_t4_puzzle_data.dart' show l5T4Puzzle;
import 'l5_t5_dialogue.dart' as l5t5Dialogue;
import 'l5_t5_puzzle_data.dart' show l5T5Puzzle;
import 'l5_t6_dialogue.dart' as l5t6Dialogue;
import 'l5_t6_puzzle_data.dart' show l5T6Puzzle;
import 'l6_final_test_dialogue.dart' as l6Final;
import 'l6_t1_dialogue.dart' as l6t1Dialogue;
import 'l6_t1_puzzle_data.dart' show l6T1Puzzle;
import 'l6_t2_dialogue.dart' as l6t2Dialogue;
import 'l6_t2_puzzle_data.dart' show l6T2Puzzle;
import 'l6_t3_dialogue.dart' as l6t3Dialogue;
import 'l6_t3_puzzle_data.dart' show l6T3Puzzle;
import 'l6_t4_dialogue.dart' as l6t4Dialogue;
import 'l6_t4_puzzle_data.dart' show l6T4Puzzle;
import 'l6_t5_dialogue.dart' as l6t5Dialogue;
import 'l6_t5_puzzle_data.dart' show l6T5Puzzle;
import 'l7_final_test_dialogue.dart' as l7Final;
import 'l7_t1_dialogue.dart' as l7t1Dialogue;
import 'l7_t1_puzzle_data.dart' show l7T1Puzzle;
import 'l7_t2_dialogue.dart' as l7t2Dialogue;
import 'l7_t2_puzzle_data.dart' show l7T2Puzzle;
import 'l7_t3_dialogue.dart' as l7t3Dialogue;
import 'l7_t3_puzzle_data.dart' show l7T3Puzzle;
import 'l7_t4_dialogue.dart' as l7t4Dialogue;
import 'l7_t4_puzzle_data.dart' show l7T4Puzzle;
import 'l7_t5_dialogue.dart' as l7t5Dialogue;
import 'l7_t5_puzzle_data.dart' show l7T5Puzzle;
import 'l7_t6_dialogue.dart' as l7t6Dialogue;
import 'l7_t6_puzzle_data.dart' show l7T6Puzzle;
import 'l8_final_test_dialogue.dart' as l8Final;
import 'l8_t1_dialogue.dart' as l8t1Dialogue;
import 'l8_t1_puzzle_data.dart' show l8T1Puzzle;
import 'l8_t2_dialogue.dart' as l8t2Dialogue;
import 'l8_t2_puzzle_data.dart' show l8T2Puzzle;
import 'l8_t3_dialogue.dart' as l8t3Dialogue;
import 'l8_t3_puzzle_data.dart' show l8T3Puzzle;
import 'l8_t4_dialogue.dart' as l8t4Dialogue;
import 'l8_t4_puzzle_data.dart' show l8T4Puzzle;
import 'l8_t5_dialogue.dart' as l8t5Dialogue;
import 'l8_t5_puzzle_data.dart' show l8T5Puzzle;
import 'l9_final_test_dialogue.dart' as l9Final;
import 'l9_t1_dialogue.dart' as l9t1Dialogue;
import 'l9_t1_puzzle_data.dart' show l9T1Puzzle;
import 'l9_t2_dialogue.dart' as l9t2Dialogue;
import 'l9_t2_puzzle_data.dart' show l9T2Puzzle;
import 'l9_t3_dialogue.dart' as l9t3Dialogue;
import 'l9_t3_puzzle_data.dart' show l9T3Puzzle;
import 'l9_t4_dialogue.dart' as l9t4Dialogue;
import 'l9_t4_puzzle_data.dart' show l9T4Puzzle;
import 'l9_t5_dialogue.dart' as l9t5Dialogue;
import 'l9_t5_puzzle_data.dart' show l9T5Puzzle;
import 'l10_final_test_dialogue.dart' as l10Final;
import 'l10_t1_dialogue.dart' as l10t1Dialogue;
import 'l10_t1_puzzle_data.dart' show l10T1Puzzle;
import 'l10_t2_dialogue.dart' as l10t2Dialogue;
import 'l10_t2_puzzle_data.dart' show l10T2Puzzle;
import 'l10_t3_dialogue.dart' as l10t3Dialogue;
import 'l10_t3_puzzle_data.dart' show l10T3Puzzle;
import 'l10_t4_dialogue.dart' as l10t4Dialogue;
import 'l10_t4_puzzle_data.dart' show l10T4Puzzle;
import 'l10_t5_dialogue.dart' as l10t5Dialogue;
import 'l10_t5_puzzle_data.dart' show l10T5Puzzle;
import 'l10_t6_dialogue.dart' as l10t6Dialogue;
import 'l10_t6_puzzle_data.dart' show l10T6Puzzle;

class BuildingTaskContent {
  const BuildingTaskContent({
    required this.puzzle,
    required this.introDialogue,
    required this.talkHint,
    required this.computerHint,
    required this.completedHint,
  });

  final PuzzleData puzzle;
  final List<DialogueLine> introDialogue;
  final String talkHint;
  final String computerHint;
  final String completedHint;
}

class BuildingLevelContent {
  const BuildingLevelContent({
    required this.number,
    required this.mapName,
    required this.npcObjectId,
    required this.pcObjectId,
    required this.managerName,
    required this.tasks,
    required this.finalTestHint,
    required this.levelCompleteHint,
    required this.finalTestIntroDialogue,
    required this.finaleDialogue,
  });

  final int number;
  final String mapName;
  final String npcObjectId;
  final String pcObjectId;
  final String managerName;
  final List<BuildingTaskContent> tasks;
  final String finalTestHint;
  final String levelCompleteHint;
  final List<DialogueLine> finalTestIntroDialogue;
  final List<DialogueLine> finaleDialogue;
}

const buildingLevels = <BuildingLevelContent>[
  BuildingLevelContent(
    number: 5,
    mapName: MapNames.library,
    npcObjectId: MapObjectIds.libraryNpc,
    pcObjectId: MapObjectIds.libraryPc,
    managerName: 'Mrs. Garcia',
    tasks: [
      BuildingTaskContent(
        puzzle: l5T1Puzzle,
        introDialogue: l5t1Dialogue.l5T1IntroDialogue,
        talkHint: l5t1Dialogue.l5T1TalkToLibrarianHint,
        computerHint: l5t1Dialogue.l5T1GoToComputerHint,
        completedHint: l5t1Dialogue.l5T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T2Puzzle,
        introDialogue: l5t2Dialogue.l5T2IntroDialogue,
        talkHint: l5t2Dialogue.l5T2TalkToLibrarianHint,
        computerHint: l5t2Dialogue.l5T2GoToComputerHint,
        completedHint: l5t2Dialogue.l5T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T3Puzzle,
        introDialogue: l5t3Dialogue.l5T3IntroDialogue,
        talkHint: l5t3Dialogue.l5T3TalkToLibrarianHint,
        computerHint: l5t3Dialogue.l5T3GoToComputerHint,
        completedHint: l5t3Dialogue.l5T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T4Puzzle,
        introDialogue: l5t4Dialogue.l5T4IntroDialogue,
        talkHint: l5t4Dialogue.l5T4TalkToLibrarianHint,
        computerHint: l5t4Dialogue.l5T4GoToComputerHint,
        completedHint: l5t4Dialogue.l5T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T5Puzzle,
        introDialogue: l5t5Dialogue.l5T5IntroDialogue,
        talkHint: l5t5Dialogue.l5T5TalkToLibrarianHint,
        computerHint: l5t5Dialogue.l5T5GoToComputerHint,
        completedHint: l5t5Dialogue.l5T5TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T6Puzzle,
        introDialogue: l5t6Dialogue.l5T6IntroDialogue,
        talkHint: l5t6Dialogue.l5T6TalkToLibrarianHint,
        computerHint: l5t6Dialogue.l5T6GoToComputerHint,
        completedHint: l5t6Dialogue.l5T6TaskCompleteHint,
      ),
    ],
    finalTestHint: l5Final.l5FinalTestHint,
    levelCompleteHint: l5Final.l5LevelCompleteHint,
    finalTestIntroDialogue: l5Final.l5FinalTestIntroDialogue,
    finaleDialogue: l5Final.l5FinaleDialogue,
  ),
  BuildingLevelContent(
    number: 6,
    mapName: MapNames.waterStation,
    npcObjectId: MapObjectIds.waterStationNpc,
    pcObjectId: MapObjectIds.waterStationPc,
    managerName: 'Mang Tony',
    tasks: [
      BuildingTaskContent(
        puzzle: l6T1Puzzle,
        introDialogue: l6t1Dialogue.l6T1IntroDialogue,
        talkHint: l6t1Dialogue.l6T1TalkToClerkHint,
        computerHint: l6t1Dialogue.l6T1GoToComputerHint,
        completedHint: l6t1Dialogue.l6T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T2Puzzle,
        introDialogue: l6t2Dialogue.l6T2IntroDialogue,
        talkHint: l6t2Dialogue.l6T2TalkToClerkHint,
        computerHint: l6t2Dialogue.l6T2GoToComputerHint,
        completedHint: l6t2Dialogue.l6T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T3Puzzle,
        introDialogue: l6t3Dialogue.l6T3IntroDialogue,
        talkHint: l6t3Dialogue.l6T3TalkToClerkHint,
        computerHint: l6t3Dialogue.l6T3GoToComputerHint,
        completedHint: l6t3Dialogue.l6T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T4Puzzle,
        introDialogue: l6t4Dialogue.l6T4IntroDialogue,
        talkHint: l6t4Dialogue.l6T4TalkToClerkHint,
        computerHint: l6t4Dialogue.l6T4GoToComputerHint,
        completedHint: l6t4Dialogue.l6T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T5Puzzle,
        introDialogue: l6t5Dialogue.l6T5IntroDialogue,
        talkHint: l6t5Dialogue.l6T5TalkToClerkHint,
        computerHint: l6t5Dialogue.l6T5GoToComputerHint,
        completedHint: l6t5Dialogue.l6T5TaskCompleteHint,
      ),
    ],
    finalTestHint: l6Final.l6FinalTestHint,
    levelCompleteHint: l6Final.l6LevelCompleteHint,
    finalTestIntroDialogue: l6Final.l6FinalTestIntroDialogue,
    finaleDialogue: l6Final.l6FinaleDialogue,
  ),
  BuildingLevelContent(
    number: 7,
    mapName: MapNames.store,
    npcObjectId: MapObjectIds.storeNpc,
    pcObjectId: MapObjectIds.storePc,
    managerName: 'Aling Nena',
    tasks: [
      BuildingTaskContent(
        puzzle: l7T1Puzzle,
        introDialogue: l7t1Dialogue.l7T1IntroDialogue,
        talkHint: l7t1Dialogue.l7T1TalkToStoreOwnerHint,
        computerHint: l7t1Dialogue.l7T1GoToComputerHint,
        completedHint: l7t1Dialogue.l7T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T2Puzzle,
        introDialogue: l7t2Dialogue.l7T2IntroDialogue,
        talkHint: l7t2Dialogue.l7T2TalkToStoreOwnerHint,
        computerHint: l7t2Dialogue.l7T2GoToComputerHint,
        completedHint: l7t2Dialogue.l7T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T3Puzzle,
        introDialogue: l7t3Dialogue.l7T3IntroDialogue,
        talkHint: l7t3Dialogue.l7T3TalkToStoreOwnerHint,
        computerHint: l7t3Dialogue.l7T3GoToComputerHint,
        completedHint: l7t3Dialogue.l7T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T4Puzzle,
        introDialogue: l7t4Dialogue.l7T4IntroDialogue,
        talkHint: l7t4Dialogue.l7T4TalkToStoreOwnerHint,
        computerHint: l7t4Dialogue.l7T4GoToComputerHint,
        completedHint: l7t4Dialogue.l7T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T5Puzzle,
        introDialogue: l7t5Dialogue.l7T5IntroDialogue,
        talkHint: l7t5Dialogue.l7T5TalkToStoreOwnerHint,
        computerHint: l7t5Dialogue.l7T5GoToComputerHint,
        completedHint: l7t5Dialogue.l7T5TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T6Puzzle,
        introDialogue: l7t6Dialogue.l7T6IntroDialogue,
        talkHint: l7t6Dialogue.l7T6TalkToStoreOwnerHint,
        computerHint: l7t6Dialogue.l7T6GoToComputerHint,
        completedHint: l7t6Dialogue.l7T6TaskCompleteHint,
      ),
    ],
    finalTestHint: l7Final.l7FinalTestHint,
    levelCompleteHint: l7Final.l7LevelCompleteHint,
    finalTestIntroDialogue: l7Final.l7FinalTestIntroDialogue,
    finaleDialogue: l7Final.l7FinaleDialogue,
  ),
  BuildingLevelContent(
    number: 8,
    mapName: MapNames.hotel,
    npcObjectId: MapObjectIds.hotelNpc,
    pcObjectId: MapObjectIds.hotelPc,
    managerName: 'Ms. Villanueva',
    tasks: [
      BuildingTaskContent(
        puzzle: l8T1Puzzle,
        introDialogue: l8t1Dialogue.l8T1IntroDialogue,
        talkHint: l8t1Dialogue.l8T1TalkToReceptionistHint,
        computerHint: l8t1Dialogue.l8T1GoToComputerHint,
        completedHint: l8t1Dialogue.l8T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T2Puzzle,
        introDialogue: l8t2Dialogue.l8T2IntroDialogue,
        talkHint: l8t2Dialogue.l8T2TalkToReceptionistHint,
        computerHint: l8t2Dialogue.l8T2GoToComputerHint,
        completedHint: l8t2Dialogue.l8T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T3Puzzle,
        introDialogue: l8t3Dialogue.l8T3IntroDialogue,
        talkHint: l8t3Dialogue.l8T3TalkToReceptionistHint,
        computerHint: l8t3Dialogue.l8T3GoToComputerHint,
        completedHint: l8t3Dialogue.l8T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T4Puzzle,
        introDialogue: l8t4Dialogue.l8T4IntroDialogue,
        talkHint: l8t4Dialogue.l8T4TalkToReceptionistHint,
        computerHint: l8t4Dialogue.l8T4GoToComputerHint,
        completedHint: l8t4Dialogue.l8T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T5Puzzle,
        introDialogue: l8t5Dialogue.l8T5IntroDialogue,
        talkHint: l8t5Dialogue.l8T5TalkToReceptionistHint,
        computerHint: l8t5Dialogue.l8T5GoToComputerHint,
        completedHint: l8t5Dialogue.l8T5TaskCompleteHint,
      ),
    ],
    finalTestHint: l8Final.l8FinalTestHint,
    levelCompleteHint: l8Final.l8LevelCompleteHint,
    finalTestIntroDialogue: l8Final.l8FinalTestIntroDialogue,
    finaleDialogue: l8Final.l8FinaleDialogue,
  ),
  BuildingLevelContent(
    number: 9,
    mapName: MapNames.busStation,
    npcObjectId: MapObjectIds.busStationNpc,
    pcObjectId: MapObjectIds.busStationPc,
    managerName: 'Mang Rodel',
    tasks: [
      BuildingTaskContent(
        puzzle: l9T1Puzzle,
        introDialogue: l9t1Dialogue.l9T1IntroDialogue,
        talkHint: l9t1Dialogue.l9T1TalkToDriverHint,
        computerHint: l9t1Dialogue.l9T1GoToComputerHint,
        completedHint: l9t1Dialogue.l9T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l9T2Puzzle,
        introDialogue: l9t2Dialogue.l9T2IntroDialogue,
        talkHint: l9t2Dialogue.l9T2TalkToDriverHint,
        computerHint: l9t2Dialogue.l9T2GoToComputerHint,
        completedHint: l9t2Dialogue.l9T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l9T3Puzzle,
        introDialogue: l9t3Dialogue.l9T3IntroDialogue,
        talkHint: l9t3Dialogue.l9T3TalkToDriverHint,
        computerHint: l9t3Dialogue.l9T3GoToComputerHint,
        completedHint: l9t3Dialogue.l9T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l9T4Puzzle,
        introDialogue: l9t4Dialogue.l9T4IntroDialogue,
        talkHint: l9t4Dialogue.l9T4TalkToDriverHint,
        computerHint: l9t4Dialogue.l9T4GoToComputerHint,
        completedHint: l9t4Dialogue.l9T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l9T5Puzzle,
        introDialogue: l9t5Dialogue.l9T5IntroDialogue,
        talkHint: l9t5Dialogue.l9T5TalkToDriverHint,
        computerHint: l9t5Dialogue.l9T5GoToComputerHint,
        completedHint: l9t5Dialogue.l9T5TaskCompleteHint,
      ),
    ],
    finalTestHint: l9Final.l9FinalTestHint,
    levelCompleteHint: l9Final.l9LevelCompleteHint,
    finalTestIntroDialogue: l9Final.l9FinalTestIntroDialogue,
    finaleDialogue: l9Final.l9FinaleDialogue,
  ),
  BuildingLevelContent(
    number: 10,
    mapName: MapNames.airportTerminal,
    npcObjectId: MapObjectIds.airportTerminalNpc,
    pcObjectId: MapObjectIds.airportTerminalPc,
    managerName: 'Captain Lim',
    tasks: [
      BuildingTaskContent(
        puzzle: l10T1Puzzle,
        introDialogue: l10t1Dialogue.l10T1IntroDialogue,
        talkHint: l10t1Dialogue.l10T1TalkToAirportManagerHint,
        computerHint: l10t1Dialogue.l10T1GoToComputerHint,
        completedHint: l10t1Dialogue.l10T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l10T2Puzzle,
        introDialogue: l10t2Dialogue.l10T2IntroDialogue,
        talkHint: l10t2Dialogue.l10T2TalkToAirportManagerHint,
        computerHint: l10t2Dialogue.l10T2GoToComputerHint,
        completedHint: l10t2Dialogue.l10T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l10T3Puzzle,
        introDialogue: l10t3Dialogue.l10T3IntroDialogue,
        talkHint: l10t3Dialogue.l10T3TalkToAirportManagerHint,
        computerHint: l10t3Dialogue.l10T3GoToComputerHint,
        completedHint: l10t3Dialogue.l10T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l10T4Puzzle,
        introDialogue: l10t4Dialogue.l10T4IntroDialogue,
        talkHint: l10t4Dialogue.l10T4TalkToAirportManagerHint,
        computerHint: l10t4Dialogue.l10T4GoToComputerHint,
        completedHint: l10t4Dialogue.l10T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l10T5Puzzle,
        introDialogue: l10t5Dialogue.l10T5IntroDialogue,
        talkHint: l10t5Dialogue.l10T5TalkToAirportManagerHint,
        computerHint: l10t5Dialogue.l10T5GoToComputerHint,
        completedHint: l10t5Dialogue.l10T5TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l10T6Puzzle,
        introDialogue: l10t6Dialogue.l10T6IntroDialogue,
        talkHint: l10t6Dialogue.l10T6TalkToAirportManagerHint,
        computerHint: l10t6Dialogue.l10T6GoToComputerHint,
        completedHint: l10t6Dialogue.l10T6TaskCompleteHint,
      ),
    ],
    finalTestHint: l10Final.l10FinalTestHint,
    levelCompleteHint: l10Final.l10LevelCompleteHint,
    finalTestIntroDialogue: l10Final.l10FinalTestIntroDialogue,
    finaleDialogue: l10Final.l10FinaleDialogue,
  ),
];

final buildingLevelsByMap = {
  for (final level in buildingLevels) level.mapName: level,
};

final buildingPuzzlesById = {
  for (final level in buildingLevels)
    for (final task in level.tasks) task.puzzle.id: task.puzzle,
};
