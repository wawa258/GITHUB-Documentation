import 'l1_t1_puzzle_data.dart';

const l8T2Puzzle = PuzzleData(
  id: 'L8-T2',
  taskNumber: 2,
  title: 'LEVEL 8 TASK 2',
  fileName: 'hotel_functions.c',
  instruction: 'Try to put the code into the right place of this file.',
  fixedLines: {
    1: 'void reserveRoom() {',
    2: '    int num, nights;',
    3: '    printf("Room number: ");',
    4: '    scanf("%d", &num);',
    5: '    printf("Nights: ");',
    6: '    scanf("%d", &nights);',
    7: '    getchar();',
    8: '',
    10: '        printf("Room is occupied.\\n");',
    11: '        return;',
    12: '    }',
    15: '    printf("Room reserved!\\n");',
    16: '}',
  },
  mode: PuzzleMode.drag,
  removeFromPool: false,
  chips: ['occupied', 'nights', '1', '0', 'rate', 'number'],
  blanks: [
    PuzzleBlank(
      number: 1,
      line: 9,
      before: '    if (rooms[num - 1].',
      after: ' == 1) {',
    ),
    PuzzleBlank(
      number: 2,
      line: 13,
      before: '    rooms[num - 1].occupied = ',
      after: ';',
    ),
    PuzzleBlank(
      number: 3,
      line: 14,
      before: '    rooms[num - 1].',
      after: ' = nights;',
    ),
  ],
  answers: ['occupied', '1', 'nights'],
  explanations: [
    PuzzleExplanation(
      number: 1,
      code: 'if (rooms[num - 1].occupied == 1)',
      description:
          'Check whether the requested room is occupied before reserving it.',
    ),
    PuzzleExplanation(
      number: 2,
      code: 'rooms[num - 1].occupied = 1;',
      description: 'Mark the room occupied after confirming it is free.',
    ),
    PuzzleExplanation(
      number: 3,
      code: 'rooms[num - 1].nights = nights;',
      description: 'Save how many nights the guest will stay.',
    ),
  ],
  hint:
      'Check the occupied field first. If free, set it to 1 and save the '
      'number of nights.',
  reward: 1000,
  wrongAnswerPenalty: 30,
  hintPenalty: 0,
  levelTaskCount: 5,
  completedMessage:
      'reserveRoom() now checks availability before marking a room occupied.',
);
