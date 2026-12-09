import 'map_object_ids.dart';
import 'l1_t1_dialogue.dart' show DialogueLine;
import 'l1_t1_puzzle_data.dart' show PuzzleData;
import 'l5_final_test_dialogue.dart' as l5_final;
import 'l5_t1_dialogue.dart' as l5_t1_dialogue;
import 'l5_t1_puzzle_data.dart' show l5T1Puzzle;
import 'l5_t2_dialogue.dart' as l5_t2_dialogue;
import 'l5_t2_puzzle_data.dart' show l5T2Puzzle;
import 'l5_t3_dialogue.dart' as l5_t3_dialogue;
import 'l5_t3_puzzle_data.dart' show l5T3Puzzle;
import 'l5_t4_dialogue.dart' as l5_t4_dialogue;
import 'l5_t4_puzzle_data.dart' show l5T4Puzzle;
import 'l5_t5_dialogue.dart' as l5_t5_dialogue;
import 'l5_t5_puzzle_data.dart' show l5T5Puzzle;
import 'l5_t6_dialogue.dart' as l5_t6_dialogue;
import 'l5_t6_puzzle_data.dart' show l5T6Puzzle;
import 'l6_final_test_dialogue.dart' as l6_final;
import 'l6_t1_dialogue.dart' as l6_t1_dialogue;
import 'l6_t1_puzzle_data.dart' show l6T1Puzzle;
import 'l6_t2_dialogue.dart' as l6_t2_dialogue;
import 'l6_t2_puzzle_data.dart' show l6T2Puzzle;
import 'l6_t3_dialogue.dart' as l6_t3_dialogue;
import 'l6_t3_puzzle_data.dart' show l6T3Puzzle;
import 'l6_t4_dialogue.dart' as l6_t4_dialogue;
import 'l6_t4_puzzle_data.dart' show l6T4Puzzle;
import 'l6_t5_dialogue.dart' as l6_t5_dialogue;
import 'l6_t5_puzzle_data.dart' show l6T5Puzzle;
import 'l7_final_test_dialogue.dart' as l7_final;
import 'l7_t1_dialogue.dart' as l7_t1_dialogue;
import 'l7_t1_puzzle_data.dart' show l7T1Puzzle;
import 'l7_t2_dialogue.dart' as l7_t2_dialogue;
import 'l7_t2_puzzle_data.dart' show l7T2Puzzle;
import 'l7_t3_dialogue.dart' as l7_t3_dialogue;
import 'l7_t3_puzzle_data.dart' show l7T3Puzzle;
import 'l7_t4_dialogue.dart' as l7_t4_dialogue;
import 'l7_t4_puzzle_data.dart' show l7T4Puzzle;
import 'l7_t5_dialogue.dart' as l7_t5_dialogue;
import 'l7_t5_puzzle_data.dart' show l7T5Puzzle;
import 'l7_t6_dialogue.dart' as l7_t6_dialogue;
import 'l7_t6_puzzle_data.dart' show l7T6Puzzle;
import 'l8_final_test_dialogue.dart' as l8_final;
import 'l8_t1_dialogue.dart' as l8_t1_dialogue;
import 'l8_t1_puzzle_data.dart' show l8T1Puzzle;
import 'l8_t2_dialogue.dart' as l8_t2_dialogue;
import 'l8_t2_puzzle_data.dart' show l8T2Puzzle;
import 'l8_t3_dialogue.dart' as l8_t3_dialogue;
import 'l8_t3_puzzle_data.dart' show l8T3Puzzle;
import 'l8_t4_dialogue.dart' as l8_t4_dialogue;
import 'l8_t4_puzzle_data.dart' show l8T4Puzzle;
import 'l8_t5_dialogue.dart' as l8_t5_dialogue;
import 'l8_t5_puzzle_data.dart' show l8T5Puzzle;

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
        introDialogue: l5_t1_dialogue.l5T1IntroDialogue,
        talkHint: l5_t1_dialogue.l5T1TalkToLibrarianHint,
        computerHint: l5_t1_dialogue.l5T1GoToComputerHint,
        completedHint: l5_t1_dialogue.l5T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T2Puzzle,
        introDialogue: l5_t2_dialogue.l5T2IntroDialogue,
        talkHint: l5_t2_dialogue.l5T2TalkToLibrarianHint,
        computerHint: l5_t2_dialogue.l5T2GoToComputerHint,
        completedHint: l5_t2_dialogue.l5T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T3Puzzle,
        introDialogue: l5_t3_dialogue.l5T3IntroDialogue,
        talkHint: l5_t3_dialogue.l5T3TalkToLibrarianHint,
        computerHint: l5_t3_dialogue.l5T3GoToComputerHint,
        completedHint: l5_t3_dialogue.l5T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T4Puzzle,
        introDialogue: l5_t4_dialogue.l5T4IntroDialogue,
        talkHint: l5_t4_dialogue.l5T4TalkToLibrarianHint,
        computerHint: l5_t4_dialogue.l5T4GoToComputerHint,
        completedHint: l5_t4_dialogue.l5T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T5Puzzle,
        introDialogue: l5_t5_dialogue.l5T5IntroDialogue,
        talkHint: l5_t5_dialogue.l5T5TalkToLibrarianHint,
        computerHint: l5_t5_dialogue.l5T5GoToComputerHint,
        completedHint: l5_t5_dialogue.l5T5TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l5T6Puzzle,
        introDialogue: l5_t6_dialogue.l5T6IntroDialogue,
        talkHint: l5_t6_dialogue.l5T6TalkToLibrarianHint,
        computerHint: l5_t6_dialogue.l5T6GoToComputerHint,
        completedHint: l5_t6_dialogue.l5T6TaskCompleteHint,
      ),
    ],
    finalTestHint: l5_final.l5FinalTestHint,
    levelCompleteHint: l5_final.l5LevelCompleteHint,
    finalTestIntroDialogue: l5_final.l5FinalTestIntroDialogue,
    finaleDialogue: l5_final.l5FinaleDialogue,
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
        introDialogue: l6_t1_dialogue.l6T1IntroDialogue,
        talkHint: l6_t1_dialogue.l6T1TalkToClerkHint,
        computerHint: l6_t1_dialogue.l6T1GoToComputerHint,
        completedHint: l6_t1_dialogue.l6T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T2Puzzle,
        introDialogue: l6_t2_dialogue.l6T2IntroDialogue,
        talkHint: l6_t2_dialogue.l6T2TalkToClerkHint,
        computerHint: l6_t2_dialogue.l6T2GoToComputerHint,
        completedHint: l6_t2_dialogue.l6T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T3Puzzle,
        introDialogue: l6_t3_dialogue.l6T3IntroDialogue,
        talkHint: l6_t3_dialogue.l6T3TalkToClerkHint,
        computerHint: l6_t3_dialogue.l6T3GoToComputerHint,
        completedHint: l6_t3_dialogue.l6T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T4Puzzle,
        introDialogue: l6_t4_dialogue.l6T4IntroDialogue,
        talkHint: l6_t4_dialogue.l6T4TalkToClerkHint,
        computerHint: l6_t4_dialogue.l6T4GoToComputerHint,
        completedHint: l6_t4_dialogue.l6T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l6T5Puzzle,
        introDialogue: l6_t5_dialogue.l6T5IntroDialogue,
        talkHint: l6_t5_dialogue.l6T5TalkToClerkHint,
        computerHint: l6_t5_dialogue.l6T5GoToComputerHint,
        completedHint: l6_t5_dialogue.l6T5TaskCompleteHint,
      ),
    ],
    finalTestHint: l6_final.l6FinalTestHint,
    levelCompleteHint: l6_final.l6LevelCompleteHint,
    finalTestIntroDialogue: l6_final.l6FinalTestIntroDialogue,
    finaleDialogue: l6_final.l6FinaleDialogue,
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
        introDialogue: l7_t1_dialogue.l7T1IntroDialogue,
        talkHint: l7_t1_dialogue.l7T1TalkToStoreOwnerHint,
        computerHint: l7_t1_dialogue.l7T1GoToComputerHint,
        completedHint: l7_t1_dialogue.l7T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T2Puzzle,
        introDialogue: l7_t2_dialogue.l7T2IntroDialogue,
        talkHint: l7_t2_dialogue.l7T2TalkToStoreOwnerHint,
        computerHint: l7_t2_dialogue.l7T2GoToComputerHint,
        completedHint: l7_t2_dialogue.l7T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T3Puzzle,
        introDialogue: l7_t3_dialogue.l7T3IntroDialogue,
        talkHint: l7_t3_dialogue.l7T3TalkToStoreOwnerHint,
        computerHint: l7_t3_dialogue.l7T3GoToComputerHint,
        completedHint: l7_t3_dialogue.l7T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T4Puzzle,
        introDialogue: l7_t4_dialogue.l7T4IntroDialogue,
        talkHint: l7_t4_dialogue.l7T4TalkToStoreOwnerHint,
        computerHint: l7_t4_dialogue.l7T4GoToComputerHint,
        completedHint: l7_t4_dialogue.l7T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T5Puzzle,
        introDialogue: l7_t5_dialogue.l7T5IntroDialogue,
        talkHint: l7_t5_dialogue.l7T5TalkToStoreOwnerHint,
        computerHint: l7_t5_dialogue.l7T5GoToComputerHint,
        completedHint: l7_t5_dialogue.l7T5TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l7T6Puzzle,
        introDialogue: l7_t6_dialogue.l7T6IntroDialogue,
        talkHint: l7_t6_dialogue.l7T6TalkToStoreOwnerHint,
        computerHint: l7_t6_dialogue.l7T6GoToComputerHint,
        completedHint: l7_t6_dialogue.l7T6TaskCompleteHint,
      ),
    ],
    finalTestHint: l7_final.l7FinalTestHint,
    levelCompleteHint: l7_final.l7LevelCompleteHint,
    finalTestIntroDialogue: l7_final.l7FinalTestIntroDialogue,
    finaleDialogue: l7_final.l7FinaleDialogue,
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
        introDialogue: l8_t1_dialogue.l8T1IntroDialogue,
        talkHint: l8_t1_dialogue.l8T1TalkToReceptionistHint,
        computerHint: l8_t1_dialogue.l8T1GoToComputerHint,
        completedHint: l8_t1_dialogue.l8T1TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T2Puzzle,
        introDialogue: l8_t2_dialogue.l8T2IntroDialogue,
        talkHint: l8_t2_dialogue.l8T2TalkToReceptionistHint,
        computerHint: l8_t2_dialogue.l8T2GoToComputerHint,
        completedHint: l8_t2_dialogue.l8T2TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T3Puzzle,
        introDialogue: l8_t3_dialogue.l8T3IntroDialogue,
        talkHint: l8_t3_dialogue.l8T3TalkToReceptionistHint,
        computerHint: l8_t3_dialogue.l8T3GoToComputerHint,
        completedHint: l8_t3_dialogue.l8T3TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T4Puzzle,
        introDialogue: l8_t4_dialogue.l8T4IntroDialogue,
        talkHint: l8_t4_dialogue.l8T4TalkToReceptionistHint,
        computerHint: l8_t4_dialogue.l8T4GoToComputerHint,
        completedHint: l8_t4_dialogue.l8T4TaskCompleteHint,
      ),
      BuildingTaskContent(
        puzzle: l8T5Puzzle,
        introDialogue: l8_t5_dialogue.l8T5IntroDialogue,
        talkHint: l8_t5_dialogue.l8T5TalkToReceptionistHint,
        computerHint: l8_t5_dialogue.l8T5GoToComputerHint,
        completedHint: l8_t5_dialogue.l8T5TaskCompleteHint,
      ),
    ],
    finalTestHint: l8_final.l8FinalTestHint,
    levelCompleteHint: l8_final.l8LevelCompleteHint,
    finalTestIntroDialogue: l8_final.l8FinalTestIntroDialogue,
    finaleDialogue: l8_final.l8FinaleDialogue,
  ),
];

final buildingLevelsByMap = {
  for (final level in buildingLevels) level.mapName: level,
};

final buildingPuzzlesById = {
  for (final level in buildingLevels)
    for (final task in level.tasks) task.puzzle.id: task.puzzle,
};
