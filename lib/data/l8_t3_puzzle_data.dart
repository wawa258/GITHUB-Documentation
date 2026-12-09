import 'l1_t1_puzzle_data.dart';

const l8T3Puzzle = PuzzleData(
  id: 'L8-T3',
  taskNumber: 3,
  title: 'LEVEL 8 TASK 3',
  fileName: 'hotel_functions.c',
  instruction: 'Read the code and predict what it prints.',
  fixedLines: {
    1: '// room 101: rate 1000, occupied = 0',
    2: '// room 102: rate 1200, occupied = 1',
    3: '// roomCount = 2',
    4: '',
    5: 'void viewRooms() {',
    6: '    for (int i = 0; i < roomCount; i++) {',
    7: '        printf("Room %d (%.0f/night): ", rooms[i].number, rooms[i].rate);',
    8: '        if (rooms[i].occupied == 0)',
    9: '            printf("Available\\n");',
    10: '        else',
    11: '            printf("Occupied\\n");',
    12: '    }',
    13: '}',
  },
  mode: PuzzleMode.predictOutput,
  removeFromPool: false,
  chips: [],
  blanks: [],
  answers: [],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code:
          'Room 101 (1000/night): Available\n'
          'Room 102 (1200/night): Occupied',
      description:
          'Room 101 has occupied = 0, so it is Available. Room 102 has '
          'occupied = 1, so it is Occupied. %.0f prints the rate with no '
          'decimal places.',
    ),
  ],
  hint:
      'A room with occupied = 0 is Available; occupied = 1 is Occupied. '
      'The %.0f format prints no decimal places.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'viewRooms() now lists every room, its nightly rate and its occupancy status.',
  choices: [
    PuzzleChoice(
      label: 'A',
      output:
          'Room 101 (1000/night): Available\n'
          'Room 102 (1200/night): Occupied',
    ),
    PuzzleChoice(
      label: 'B',
      output:
          'Room 101 (1000/night): Available\n'
          'Room 102 (1200/night): Available',
    ),
    PuzzleChoice(
      label: 'C',
      output:
          'Room 101 (1000/night): Occupied\n'
          'Room 102 (1200/night): Available',
    ),
    PuzzleChoice(
      label: 'D',
      output:
          'Room 101 (1000.00/night): Available\n'
          'Room 102 (1200.00/night): Occupied',
    ),
  ],
  correctChoice: 'A',
);
