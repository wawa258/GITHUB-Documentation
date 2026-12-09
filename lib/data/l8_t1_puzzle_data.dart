import 'l1_t1_puzzle_data.dart';

const l8T1Puzzle = PuzzleData(
  id: 'L8-T1',
  taskNumber: 1,
  title: 'LEVEL 8 TASK 1',
  fileName: 'hotel_functions.h',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: '#define MAX_ROOMS 10',
    2: '',
    3: 'struct Room {',
    4: '    int number;',
    7: '    int nights;',
    8: '};',
    9: '',
    10: 'void viewRooms();',
    11: 'void reserveRoom();',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['float', 'int', 'occupied', 'occupied', 'checkOut', 'checkout'],
  blanks: [
    PuzzleBlank(number: 1, line: 5, before: '    ', after: ' rate;'),
    PuzzleBlank(
      number: 2,
      line: 6,
      before: '    int ',
      after: ';    // 0 = free, 1 = occupied',
    ),
    PuzzleBlank(number: 3, line: 12, before: 'void ', after: '();'),
  ],
  answers: ['float', 'occupied', 'checkOut'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'float rate;',
      description: 'A nightly room rate can include decimal amounts.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'int occupied;',
      description:
          'The occupied flag is an integer: 0 means free, 1 means occupied.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'void checkOut();',
      description:
          'checkOut is the function that frees a room after a guest leaves.',
    ),
  ],
  hint:
      'Use float for a price with decimals, occupied for the 0-or-1 room flag, '
      'and checkOut for the last function.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage: 'The hotel header now describes each room and declares the hotel functions.',
);
